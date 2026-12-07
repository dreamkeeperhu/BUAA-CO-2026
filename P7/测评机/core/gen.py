# 随机冒险程序生成器（P6 的 28 条指令）
#   R 型   add sub addu subu and or slt sltu
#   I 型   addi andi ori lui
#   访存   lb lh lw sb sh sw
#   乘除   mult multu div divu mfhi mflo mthi mtlo
#   跳转   beq bne jal jr（外加 nop）
#
# 思路：一边生成一边用一个小模拟器"执行"，所以生成时知道每个寄存器、HI/LO、内存的当前值，
#   - 访存地址一定合法（lw/sw 4 字节对齐、lh/sh 2 字节对齐，在 DM 范围内）
#   - add/sub/addi 不会溢出（会溢出就换一条，MARS 遇到溢出会报异常停下）
#   - div/divu 的除数不会是 0（官方不保证除 0 的结果）
#   - beq/bne 跳不跳心里有数，可以控制大约一半跳一半不跳
# 寄存器只用 $0~$7 和 $31，写来读去非常密集，专门制造"刚写就读"的冒险。
# 生成的同时记下实际执行顺序，供 fuzz.py 统计覆盖率。
import random

MASK = 0xffffffff
POOL = [1, 2, 3, 4, 5, 6, 7]
R_OPS = ['add', 'sub', 'addu', 'subu', 'and', 'or', 'slt', 'sltu']
LOADS = ['lw', 'lh', 'lb']
STORES = ['sw', 'sh', 'sb']
MD_OPS = ['mult', 'multu', 'div', 'divu']


def s32(x):
    x &= MASK
    return x - (1 << 32) if x >> 31 else x


def sext(x, bits):
    return x - (1 << bits) if x >> (bits - 1) else x


def align(op, a):
    """这个访存指令要求的对齐"""
    return a % 4 == 0 if op in ('lw', 'sw') else a % 2 == 0 if op in ('lh', 'sh') else True


class Gen:
    def __init__(self, seed, size=260):
        self.rnd = random.Random(seed)
        self.size = size
        self.R = [0] * 32
        self.HI = self.LO = 0
        self.M = {}         # 按字存：对齐地址 → 32 位
        self.main = []      # 主程序：(文本 或 label)
        self.funcs = []     # jal 调用的函数体，统一放在主程序后面
        self.trace = []     # 实际执行顺序：(类别, 目的寄存器, [(槽位, 寄存器)])
        self.nlabel = 0
        self.no_write = set()   # 当前禁止写的寄存器（循环计数器、函数里的 $31）

    # ---------------- 小工具 ----------------
    def label(self, p):
        self.nlabel += 1
        return f'{p}{self.nlabel}'

    def pc(self):
        """主程序下一条指令的地址（函数体不需要知道自己的地址）"""
        return 0x3000 + 4 * sum(1 for x in self.main if not x.endswith(':'))

    def src(self):
        r = self.rnd.random()
        if r < 0.08: return 0
        if r < 0.20: return 31
        return self.rnd.choice(POOL)

    def dst(self, allow31=True):
        while True:
            r = self.rnd.random()
            d = 0 if r < 0.05 else 31 if (r < 0.12 and allow31) else self.rnd.choice(POOL)
            if d not in self.no_write:
                return d

    def w(self, d, v):
        if d:
            self.R[d] = v & MASK

    def load(self, op, a):
        word = self.M.get(a & ~3, 0)
        if op == 'lw': return word
        if op == 'lh': return sext((word >> (8 * (a & 2))) & 0xffff, 16) & MASK
        return sext((word >> (8 * (a & 3))) & 0xff, 8) & MASK

    def store(self, op, a, v):
        base, word = a & ~3, self.M.get(a & ~3, 0)
        if op == 'sw':
            word = v
        elif op == 'sh':
            k = 8 * (a & 2)
            word = word & ~(0xffff << k) | (v & 0xffff) << k
        else:
            k = 8 * (a & 3)
            word = word & ~(0xff << k) | (v & 0xff) << k
        self.M[base] = word & MASK

    # ---------------- 这条指令会写进目的寄存器的值（不改状态） ----------------
    def value(self, ins, pc=None):
        R, op = self.R, ins[0]
        if op in R_OPS:
            s, t = R[ins[2]], R[ins[3]]
            return {'add': s + t, 'addu': s + t, 'sub': s - t, 'subu': s - t, 'and': s & t, 'or': s | t,
                    'slt': int(s32(s) < s32(t)), 'sltu': int(s < t)}[op] & MASK
        if op == 'ori':  return R[ins[2]] | ins[3]
        if op == 'andi': return R[ins[2]] & ins[3]
        if op == 'addi': return (R[ins[2]] + ins[3]) & MASK
        if op == 'lui':  return ins[2] << 16
        if op in LOADS:  return self.load(op, (R[ins[3]] + ins[2]) & MASK)
        if op == 'mfhi': return self.HI
        if op == 'mflo': return self.LO
        if op == 'jal':  return pc + 8

    # ---------------- 执行一条并记录 ----------------
    def run(self, ins, pc=None):
        op = ins[0]
        R = self.R
        if op in R_OPS:
            self.w(ins[1], self.value(ins))
            self.trace.append(('R', ins[1], [('R.rs', ins[2]), ('R.rt', ins[3])]))
        elif op in ('ori', 'andi', 'addi'):
            self.w(ins[1], self.value(ins))
            self.trace.append(('I', ins[1], [('I.rs', ins[2])]))
        elif op == 'lui':
            self.w(ins[1], self.value(ins))
            self.trace.append(('lui', ins[1], []))
        elif op in LOADS:
            self.w(ins[1], self.value(ins))
            self.trace.append(('ld', ins[1], [('ld.base', ins[3])]))
        elif op in STORES:
            _, t, imm, b = ins
            self.store(op, (R[b] + imm) & MASK, R[t])
            self.trace.append(('st', 0, [('st.base', b), ('st.rt', t)]))
        elif op in MD_OPS:
            _, s, t = ins
            a, b = R[s], R[t]
            if op == 'mult':  p = s32(a) * s32(b); self.HI, self.LO = (p >> 32) & MASK, p & MASK
            if op == 'multu': p = a * b;           self.HI, self.LO = (p >> 32) & MASK, p & MASK
            if op == 'divu':  self.HI, self.LO = a % b, a // b
            if op == 'div':   # MIPS 向 0 取整，余数和被除数同号（Python 的 // 是向下取整）
                q = abs(s32(a)) // abs(s32(b)) * (1 if (s32(a) < 0) == (s32(b) < 0) else -1)
                self.HI, self.LO = (s32(a) - q * s32(b)) & MASK, q & MASK
            self.trace.append(('md', 0, [('md.rs', s), ('md.rt', t)]))
        elif op in ('mthi', 'mtlo'):
            if op == 'mthi': self.HI = R[ins[1]]
            else:            self.LO = R[ins[1]]
            self.trace.append(('mt', 0, [('mt.rs', ins[1])]))
        elif op in ('mfhi', 'mflo'):
            self.w(ins[1], self.value(ins))
            self.trace.append(('mf', ins[1], []))
        elif op in ('beq', 'bne'):
            _, s, t, _l = ins
            self.trace.append(('br', 0, [('br.rs', s), ('br.rt', t)]))
            return (R[s] == R[t]) == (op == 'beq')
        elif op == 'jal':
            self.w(31, self.value(ins, pc))
            self.trace.append(('jal', 31, []))
        elif op == 'jr':
            self.trace.append(('jr', 0, [('jr.rs', ins[1])]))
        elif op == 'nop':
            self.trace.append(('nop', 0, []))

    @staticmethod
    def text(ins):
        op = ins[0]
        if op in R_OPS: return f'{op} ${ins[1]}, ${ins[2]}, ${ins[3]}'
        if op in ('ori', 'andi'): return f'{op} ${ins[1]}, ${ins[2]}, 0x{ins[3]:04x}'
        if op == 'addi': return f'addi ${ins[1]}, ${ins[2]}, {ins[3]}'
        if op == 'lui': return f'lui ${ins[1]}, 0x{ins[2]:04x}'
        if op in LOADS or op in STORES: return f'{op} ${ins[1]}, {ins[2]}(${ins[3]})'
        if op in MD_OPS: return f'{op} ${ins[1]}, ${ins[2]}'
        if op in ('mthi', 'mtlo', 'mfhi', 'mflo', 'jr'): return f'{op} ${ins[1]}'
        if op in ('beq', 'bne'): return f'{op} ${ins[1]}, ${ins[2]}, {ins[3]}'
        if op == 'jal': return f'jal {ins[1]}'
        return 'nop'

    def emit(self, ins, out=None, execute=True):
        """out=None 表示放进主程序（此时知道 pc）"""
        pc = self.pc() if out is None else None
        (self.main if out is None else out).append(self.text(ins))
        return self.run(ins, pc) if execute else None

    # ---------------- 随机一条"普通"指令 ----------------
    def fix_overflow(self, ins):
        """add/sub/addi 会溢出就换成不检查溢出的写法"""
        op = ins[0]
        if op in ('add', 'sub'):
            s, t = s32(self.R[ins[2]]), s32(self.R[ins[3]])
            v = s + t if op == 'add' else s - t
            if not -(1 << 31) <= v < (1 << 31):
                return (op + 'u',) + ins[1:]
        if op == 'addi':
            v = s32(self.R[ins[2]]) + ins[3]
            if not -(1 << 31) <= v < (1 << 31):
                return ('ori', ins[1], ins[2], ins[3] & 0xffff)
        return ins

    def rand_alu(self, allow31=True):
        r = self.rnd.random()
        d = self.dst(allow31)
        if r < 0.45:
            return self.fix_overflow((self.rnd.choice(R_OPS), d, self.src(), self.src()))
        if r < 0.80:
            op = self.rnd.choice(['ori', 'andi', 'addi'])
            if op == 'addi':
                imm = self.rnd.choice([0, 1, -1, 4, -4, 32767, -32768, self.rnd.randrange(-32768, 32768)])
            else:
                imm = self.rnd.choice([0, 1, 4, 0x8000, 0xffff, self.rnd.randrange(1 << 16)])
            return self.fix_overflow((op, d, self.src(), imm))
        return ('lui', d, self.rnd.choice([0, 1, 0x8000, 0xffff, self.rnd.randrange(1 << 16)]))

    def rand_md(self, allow31=True):
        """乘除类一条：div/divu 的除数是 0 就换成乘法"""
        r = self.rnd.random()
        if r < 0.45:
            op, s, t = self.rnd.choice(MD_OPS), self.src(), self.src()
            if op in ('div', 'divu') and self.R[t] == 0:
                op = op.replace('div', 'mult')
            return (op, s, t)
        if r < 0.65:
            return (self.rnd.choice(['mthi', 'mtlo']), self.src())
        return (self.rnd.choice(['mfhi', 'mflo']), self.dst(allow31))

    def mem_addr(self, op='sw'):
        a = 4 * self.rnd.randrange(0, 32)                  # 数据区 0x00~0x7f
        if op in ('lh', 'sh'): a += 2 * self.rnd.randrange(2)
        if op in ('lb', 'sb'): a += self.rnd.randrange(4)
        return a

    def rand_mem_base0(self, allow31=True):
        """基址 $0 的访存：任何时候都安全（循环体、延迟槽里用）"""
        if self.rnd.random() < 0.5:
            op = self.rnd.choice(LOADS)
            return (op, self.dst(allow31), self.mem_addr(op), 0)
        op = self.rnd.choice(STORES)
        return (op, self.src(), self.mem_addr(op), 0)

    def rand_simple(self, allow31=True):
        r = self.rnd.random()
        if r < 0.58: return self.rand_alu(allow31)
        if r < 0.78: return self.rand_mem_base0(allow31)
        if r < 0.95: return self.rand_md(allow31)
        return ('nop',)

    # ---------------- 各种"块" ----------------
    def blk_mem(self, out=None, allow31=True):
        """基址寄存器访存：必要时先写基址（ori / lui / subu / lw / mflo 五种写法），再隔 0~2 条访存"""
        op = self.rnd.choice(LOADS + STORES)
        target = self.mem_addr(op)
        b = self.rnd.choice(POOL + [31])
        if b in self.no_write or not (-32768 <= target - s32(self.R[b]) <= 32767) or self.rnd.random() < 0.5:
            b = self.rnd.choice([x for x in POOL if x not in self.no_write])
            k = self.rnd.random()
            ptrs = [a for a, v in self.M.items() if v < 0x80 and v % 4 == 0]
            if k < 0.30:   setter = ('ori', b, 0, self.mem_addr())
            elif k < 0.45: setter = ('lui', b, 0)
            elif k < 0.60: setter = ('subu', b, b, b)
            elif k < 0.80 and ptrs: setter = ('lw', b, self.rnd.choice(ptrs), 0)
            elif self.LO < 0x80: setter = ('mflo', b)
            else:
                setter = ('ori', b, 0, self.mem_addr())    # 内存和 LO 里都没有可用的指针
            self.emit(setter, out)
            self.no_write.add(b)
            for _ in range(self.rnd.choice([0, 0, 1, 2])):
                self.emit(self.rand_alu(allow31), out)
            self.no_write.discard(b)
        imm = target - s32(self.R[b])
        if op in LOADS:
            self.emit((op, self.dst(allow31), imm, b), out)
        else:
            self.emit((op, self.src(), imm, b), out)

    def blk_branch(self, out=None, allow31=True):
        """前向 beq/bne：约一半跳；跳过 0~3 条；延迟槽总是执行"""
        s = self.src()
        same = [r for r in [0, 31] + POOL if self.R[r] == self.R[s]]
        t = self.rnd.choice(same) if self.rnd.random() < 0.5 else self.src()
        L = self.label('b')
        taken = self.emit((self.rnd.choice(['beq', 'bne']), s, t, L), out)
        self.emit(self.rand_simple(allow31), out)                  # 延迟槽
        for _ in range(self.rnd.choice([0, 1, 1, 2, 3])):
            self.emit(self.rand_alu(allow31), out, execute=not taken)
        (self.main if out is None else out).append(L + ':')

    def blk_mdu(self):
        """乘除密集段：乘除、mt、mf 和普通指令挤在一起，隔 0~6 条不等，专门压暂停"""
        for _ in range(self.rnd.randint(3, 8)):
            k = self.rnd.random()
            if k < 0.30:   self.emit(self.rand_md())
            elif k < 0.55: self.emit((self.rnd.choice(['mfhi', 'mflo']), self.dst()))
            else:
                for _ in range(self.rnd.choice([0, 1, 2, 3, 4, 5, 6])):
                    self.emit(self.rand_alu())

    def mem31(self):
        """以刚被 jal 写好的 $31 为基址访存（$31 ≈ 0x30xx，偏移是负数）"""
        op = self.rnd.choice(LOADS + STORES)
        imm = self.mem_addr(op) - s32(self.R[31])
        if op in LOADS:
            return (op, self.dst(False), imm, 31)
        return (op, self.src(), imm, 31)

    def blk_call(self):
        """jal 到函数，函数体 0~4 条（读 $31 概率高），再用五种方式之一返回"""
        F = self.label('f')
        self.emit(('jal', F))
        # 函数体先"执行"（执行顺序：jal → 延迟槽 → 函数 → jr → 延迟槽 → 回到 jal+8）
        slot = self.mem31() if self.rnd.random() < 0.25 else self.rand_simple(allow31=False)
        body = [F + ':']
        self.main.append(self.text(slot)); self.run(slot)
        self.no_write.add(31)
        for _ in range(self.rnd.choice([0, 0, 1, 2, 3, 4])):
            k = self.rnd.random()
            if k < 0.20:
                self.emit(('addu', self.dst(False), 31, self.src()), body)
            elif k < 0.30:
                self.emit(('mult', 31, self.src()), body)
            elif k < 0.42:
                self.emit(self.mem31(), body)
            elif k < 0.5:
                self.blk_branch(body, allow31=False)
            else:
                self.emit(self.rand_simple(allow31=False), body)
        k = self.rnd.random()
        if k < 0.35:
            ret = 31
        else:
            ret = self.rnd.choice(POOL)
            if k < 0.5:    self.emit(('addu', ret, 31, 0), body)
            elif k < 0.65: self.emit(('ori', ret, 31, 0), body)
            elif k < 0.8:
                self.emit(('mthi', 31), body)
                self.emit(('mfhi', ret), body)
            else:
                self.emit(('sw', 31, 0x100, 0), body)
                self.emit(('lw', ret, 0x100, 0), body)
            self.no_write.add(ret)
            for _ in range(self.rnd.choice([0, 0, 1, 2])):
                self.emit(self.rand_alu(False), body)
            self.no_write.discard(ret)
        self.emit(('jr', ret), body)
        self.emit(self.rand_simple(allow31=False), body)           # jr 的延迟槽
        self.no_write.discard(31)
        self.funcs.append(body)

    def pick_producer(self, r, old, need_addr):
        """挑一条写 r 的指令，新值和旧值不同；need_addr 时新值还得是合法的字地址。
        mf 类要先用 mthi/mtlo 把想要的值放进 HI/LO，返回 (准备指令, 写 r 的指令)"""
        rnd = self.rnd
        good = lambda v: v != old and (not need_addr or (v < 0x80 and v % 4 == 0))
        for _ in range(20):
            kind = rnd.choice(['R', 'I', 'lui', 'ld', 'mf'])
            prep = None
            if kind == 'R':
                p = ('subu', r, rnd.choice([x for x in [0] + POOL if self.R[x] == 0]), 0) if need_addr \
                    else self.fix_overflow((rnd.choice(R_OPS), r, self.src(), self.src()))
            elif kind == 'I':
                p = ('ori', r, 0, self.mem_addr()) if need_addr \
                    else self.fix_overflow((rnd.choice(['ori', 'addi']), r, self.src(), rnd.randrange(1, 1 << 15)))
            elif kind == 'lui':
                p = ('lui', r, 0 if need_addr else rnd.randrange(1, 1 << 16))
            elif kind == 'ld':
                op = 'lw' if need_addr else rnd.choice(LOADS)
                cands = [a for a in range(0, 0x80, 1 if op == 'lb' else 2 if op == 'lh' else 4)
                         if good(self.load(op, a))]
                p = (op, r, rnd.choice(cands), 0) if cands else None
            else:
                ys = [y for y in [0, 31] + POOL if y != r and good(self.R[y])]
                if not ys: continue
                hi = rnd.random() < 0.5
                prep, p = ('mthi' if hi else 'mtlo', rnd.choice(ys)), ('mfhi' if hi else 'mflo', r)
                if good(self.HI if hi else self.LO) and rnd.random() < 0.3:
                    prep = None                            # HI/LO 里现成的值就能用
            if p is None: continue
            if prep is None and not good(self.value(p)): continue
            return prep, p
        return None, None

    def blk_pair(self):
        """定向配对：某条指令写 r，隔 0~2 条，另一条指令读 r。
        新值一定和旧值不同；beq/bne 会挑一个"用新值跳、用旧值不跳"（或反过来）的对手，
        这样只要 CPU 读到旧值，输出就一定不一样。乘除/mt 读完会紧跟一条 mf 把结果写出来。"""
        rnd = self.rnd
        slot = rnd.choice(['R.rs', 'R.rt', 'I.rs', 'ld.base', 'st.base', 'st.rt', 'br.rs', 'br.rt',
                           'md.rs', 'md.rt', 'mt.rs'])
        r = rnd.choice([x for x in POOL if x not in self.no_write])
        old = self.R[r]
        prep, p = self.pick_producer(r, old, slot in ('ld.base', 'st.base'))
        if p is None:
            return
        if prep: self.emit(prep)
        self.emit(p)
        self.no_write.add(r)
        for _ in range(rnd.choice([0, 0, 1, 2])):
            self.emit(self.rand_alu())
        self.no_write.discard(r)
        new = self.R[r]
        x, d = self.src(), self.dst()
        if slot == 'R.rs':   self.emit(('addu', d, r, x))
        elif slot == 'R.rt': self.emit(('subu', d, x, r))
        elif slot == 'I.rs': self.emit(('ori', d, r, rnd.randrange(1 << 16)))
        elif slot == 'ld.base':
            op = rnd.choice(LOADS)
            self.emit((op, d, self.mem_addr(op) - s32(new), r))
        elif slot == 'st.base':
            op = rnd.choice(STORES)
            self.emit((op, x, self.mem_addr(op) - s32(new), r))
        elif slot == 'st.rt':
            self.emit(('sw', r, self.mem_addr(), 0))
        elif slot in ('md.rs', 'md.rt'):
            y = rnd.choice([z for z in POOL if z != r and self.R[z] not in (0, 1)] or [r])
            s, t = (r, y) if slot == 'md.rs' else (y, r)
            op = rnd.choice(MD_OPS)
            if op in ('div', 'divu') and self.R[t] == 0:
                op = op.replace('div', 'mult')
            self.emit((op, s, t))
            self.emit((rnd.choice(['mfhi', 'mflo']), self.dst()))
        elif slot == 'mt.rs':
            hi = rnd.random() < 0.5
            self.emit(('mthi' if hi else 'mtlo', r))
            self.emit(('mfhi' if hi else 'mflo', self.dst()))
        else:
            eq_new = [y for y in [0, 31] + POOL if y != r and self.R[y] == new]
            eq_old = [y for y in [0, 31] + POOL if y != r and self.R[y] == old]
            y = rnd.choice(eq_new or eq_old or [x])
            L = self.label('b')
            op = rnd.choice(['beq', 'bne'])
            taken = self.emit((op, r, y, L) if slot == 'br.rs' else (op, y, r, L))
            self.emit(self.rand_simple())
            for _ in range(rnd.choice([1, 2])):                    # 跳过的这几条会写寄存器，跳错就能看出来
                self.emit(('ori', rnd.choice(POOL), 0, rnd.randrange(1, 1 << 16)), execute=not taken)
            self.main.append(L + ':')

    def blk_loop(self):
        """后向跳转：ori $6 计数，$7 = 1，循环 1~4 次"""
        n = self.rnd.randint(1, 4)
        self.emit(('ori', 6, 0, n))
        self.emit(('ori', 7, 0, 1))
        self.no_write |= {6, 7}
        L, Lout = self.label('loop'), self.label('out')

        # 循环里每一遍的值都不同：会溢出的、除数可能为 0 的，统一换成安全的写法
        def u(x):
            if x[0] in ('add', 'sub'): return (x[0] + 'u',) + x[1:]
            if x[0] == 'addi': return ('ori', x[1], x[2], x[3] & 0xffff)
            if x[0] in ('div', 'divu'): return (x[0].replace('div', 'mult'),) + x[1:]
            return x
        body = [u(self.rand_simple()) for _ in range(self.rnd.randint(1, 5))]
        slot1, slot2 = u(self.rand_simple()), u(self.rand_simple())
        self.no_write -= {6, 7}
        # 退出用 beq（跳出去）或 bne（跳回来）都行
        if self.rnd.random() < 0.5:
            tail = [('beq', 6, 0, Lout), slot1, ('beq', 0, 0, L), slot2]
        else:
            tail = [('bne', 6, 0, L), slot1]
        self.main.append(L + ':')
        for x in body + [('subu', 6, 6, 7)] + tail:
            self.main.append(self.text(x))
        self.main.append(Lout + ':')
        # 执行 n 遍（循环里没有 jal，不需要 pc）
        for i in range(n):
            for x in body + [('subu', 6, 6, 7)] + tail[:2]:
                self.run(x)
            if tail[0][0] == 'beq' and i < n - 1:
                self.run(('beq', 0, 0, L)); self.run(slot2)

    # ---------------- 整个程序 ----------------
    def build(self):
        for r in POOL + [31]:                                      # 初值：有正有负有大数
            self.emit(('lui', r, self.rnd.randrange(1 << 16)))
            self.emit(('ori', r, r, self.rnd.randrange(1 << 16)))
        for r in POOL:                                             # 内存里先放些各不相同的数
            self.emit(('sw', r, self.mem_addr(), 0))
        while len(self.main) < self.size:
            k = self.rnd.random()
            if k < 0.28:   self.emit(self.rand_simple())
            elif k < 0.52: self.blk_pair()
            elif k < 0.62: self.blk_mem()
            elif k < 0.72: self.blk_branch()
            elif k < 0.82: self.blk_mdu()
            elif k < 0.95: self.blk_call()
            else:          self.blk_loop()
        end = self.label('end')
        lines = self.main + [f'beq $0, $0, {end}', 'nop']
        for f in self.funcs:
            lines += f
        lines.append(end + ':')
        return '\n'.join(('' if l.endswith(':') else '    ') + l for l in lines) + '\n'


if __name__ == '__main__':
    import sys
    print(Gen(int(sys.argv[1]) if len(sys.argv) > 1 else 1).build(), end='')
