# P7 随机程序生成器：在 P6 的 gen.py（28 条指令、冒险密集）上加异常、中断和 CP0。
#
# 新加的东西
#   CP0      mfc0 / mtc0（SR、EPC），mfc0 当生产者、mtc0 当消费者；main 里的 eret（隔 0~2 条紧跟 mtc0 EPC）
#   同步异常  Ov（add/sub/addi）、AdEL/AdES（不对齐、越界、Timer 规则、算地址溢出）、syscall、RI（ri/rir/rix）
#   取指异常  jr / eret 跳到坏地址
#   延迟槽    beq/bne/jal/jr 的延迟槽里放异常指令（BD = 1）
#   外部中断  每个程序最多一个受害者（官方 tb 只触发一次），优先挑"有意思"的指令当受害者
#   Timer    读写 CTRL / PRESET / COUNT（CTRL 第 0 位永远是 0，不计数，不产生 IRQ）
#
# 处理程序（HANDLER）统一：打印 Cause → $26、EPC → $27；
#   中断：写 0x7f20，回到 EPC；
#   同步异常：$30 != 0 就回到 $30 并清 0（延迟槽和取指异常用，因为它们 EPC + 4 回不去），否则 EPC + 4。
#
# 和 MARS 对拍要避开的地方（MARS 和硬件的模型本来就不一样，不是 CPU 的 bug）：
#   - 中断只在 IE = 1、EXL = 0 时到来（SR 永远保留 0x1001），避开"晚受理"差一条的问题
#   - 受害者的前一条（MARS 的 p7irq 地址）必须是紧挨着顺序执行过来的，而且不能是异常指令、mfc0、eret
#   - mtc0 不写 Cause；mfc0 只读 12/13/14；不读 0x7f20；Timer 不开计数
import random
from collections import Counter
from gen import Gen, s32, MASK, POOL, R_OPS, LOADS, STORES, MD_OPS

INT, ADEL, ADES, SYSCALL, RI, OV = 0, 4, 5, 8, 10, 12
JUMPS = ('beq', 'bne', 'jal', 'jr')
FAKE_RI = ('ri', 'rir', 'rix')        # mars_ext 里的假指令：0xfc000000 / 0x0000003f / 0x7c000000
TIMERS = (0x7f00, 0x7f10)

HANDLER = """
.ktext 0x4180
    mfc0 $26, $13
    mfc0 $27, $14
    andi $25, $26, 0x7c
    bne  $25, $0, h_exc
    nop
    ori  $25, $0, 0x7f20
    sw   $0, 0($25)
    eret
h_exc:
    beq  $30, $0, h_next
    nop
    mtc0 $30, $14
    ori  $30, $0, 0
    eret
h_next:
    ori  $25, $0, 4
    addu $27, $27, $25
    mtc0 $27, $14
    eret
"""

BAD_FETCH = [0x3001, 0x3002, 0x3003, 0x2ffc, 0x0, 0x1000, 0x7000, 0x7004, 0x7f00, 0x4182,
             0x6ffe, 0x10000, 0x80000000, 0xfffffffc]
BAD_RANGE = [0x3000, 0x3004, 0x4180, 0x6ffc, 0x7000, 0x7efc, 0x7f0c, 0x7f1c, 0x7f24, 0x7f30,
             0x8000, 0x10000, 0x7ffffffc, 0x80000000, 0xfffffffc]


class Gen7(Gen):
    def __init__(self, seed, size=320):
        super().__init__(seed, size)
        self.sr, self.cause, self.epc = 0, 0, 0
        self.tc = {b: [0, 0] for b in TIMERS}       # 每个 Timer：[CTRL, PRESET]，COUNT 永远 0
        self.last_exec = None                        # 上一条执行的主程序指令 (pc, op)；不知道就 None
        self.no_victim = False                       # mtc0 EPC 和 eret 之间不能被中断
        self.irq_target = None
        self.irq_from = self.rnd.randint(40, size - 60) if self.rnd.random() < 0.85 else None
        self.n_main = 0
        self.md_pcs = []                             # 主程序里乘除指令的地址（坏取指故意取到它们）
        self.tags = Counter()

    # ---------------- 模型：访存 ----------------
    def load(self, op, a):
        for b in TIMERS:
            if b <= a <= b + 11:
                return [self.tc[b][0], self.tc[b][1], 0][(a - b) >> 2]
        return super().load(op, a)

    def store(self, op, a, v):
        for b in TIMERS:
            if b <= a <= b + 11:
                k = (a - b) >> 2
                self.tc[b][k] = v & 0xf if k == 0 else v
                return
        super().store(op, a, v)

    def exc_of(self, ins):
        """按课程规则，这条指令现在执行会出什么异常（0 = 没事）"""
        op, R = ins[0], self.R
        if op == 'syscall': return SYSCALL
        if op in FAKE_RI: return RI
        if op in ('add', 'sub'):
            s, t = s32(R[ins[2]]), s32(R[ins[3]])
            v = s + t if op == 'add' else s - t
            return OV if not -(1 << 31) <= v < (1 << 31) else 0
        if op == 'addi':
            v = s32(R[ins[2]]) + ins[3]
            return OV if not -(1 << 31) <= v < (1 << 31) else 0
        if op in LOADS or op in STORES:
            ld = op in LOADS
            code = ADEL if ld else ADES
            raw = s32(R[ins[3]]) + ins[2]
            if not -(1 << 31) <= raw < (1 << 31): return code
            a = raw & MASK
            n = {'lw': 4, 'sw': 4, 'lh': 2, 'sh': 2}.get(op, 1)
            if a % n: return code
            if a <= 0x2fff: return 0
            for b in TIMERS:
                if b <= a <= b + 11:
                    return code if n != 4 or (not ld and a - b == 8) else 0
            if 0x7f20 <= a <= 0x7f23:
                assert not ld, '不该读 0x7f20'
                return 0
            return code
        return 0

    # ---------------- 模型：执行 ----------------
    def run(self, ins, pc=None):
        if pc is None:
            self.last_exec = None
        op = ins[0]
        if op == 'mfc0':
            self.w(ins[1], {12: self.sr, 13: self.cause, 14: self.epc}[ins[2]])
            self.trace.append(('c0', ins[1], []))
        elif op == 'mtc0':
            if ins[2] == 12:
                v = self.R[ins[1]]
                assert v & 0x1001 == 0x1001 and not v & 2, 'SR 必须保留 IE、IM[12]，EXL 为 0'
                self.sr = v & 0xfc03
            else:
                self.epc = self.R[ins[1]]
            self.trace.append(('mtc0', 0, [('c0.rt', ins[1])]))
        elif op == 'eret':
            self.trace.append(('eret', 0, []))
        else:
            return super().run(ins, pc)

    def value(self, ins, pc=None):
        if ins[0] == 'mfc0':
            return {12: self.sr, 13: self.cause, 14: self.epc}[ins[2]]
        return super().value(ins, pc)

    @staticmethod
    def text(ins):
        op = ins[0]
        if op in ('mfc0', 'mtc0'): return f'{op} ${ins[1]}, ${ins[2]}'
        if op in ('eret', 'syscall') + FAKE_RI: return op
        return Gen.text(ins)

    def take_exc(self, code, pc, bd):
        """受理一个同步异常：模拟处理程序"""
        epc = (pc - 4 if bd else pc) & MASK
        self.cause = bd << 31 | code << 2
        self.R[26], self.R[27], self.R[25] = self.cause, epc, code << 2
        if self.R[30]:
            self.epc, self.R[30] = self.R[30], 0
        else:
            self.R[25], self.R[27] = 4, (epc + 4) & MASK
            self.epc = (epc + 4) & MASK
        self.last_exec = None

    def interesting(self, ins):
        op = ins[0]
        return (self.exc_of(ins) != 0 or op in (*JUMPS, *STORES, *LOADS, *MD_OPS)
                or op in ('mthi', 'mtlo', 'mfhi', 'mflo', 'mfc0', 'mtc0')
                or (self.last_exec and self.last_exec[1] in JUMPS))

    def maybe_irq(self, ins, pc):
        if self.irq_from is None or self.irq_target is not None or self.n_main < self.irq_from:
            return
        if self.no_victim or ins[0] == 'eret':
            return
        if not self.last_exec or self.last_exec[0] != pc - 4 or self.last_exec[1] in ('mfc0', 'eret'):
            return
        if not self.interesting(ins) and self.n_main < self.irq_from + 40 and self.rnd.random() < 0.85:
            return
        bd = self.last_exec[1] in JUMPS
        self.irq_target = pc
        self.epc = (pc - 4 if bd else pc) & MASK
        self.cause = bd << 31                          # 处理程序写了 0x7f20，回来以后 IP 已经清掉
        self.R[26], self.R[27], self.R[25] = 0x1000 | bd << 31, self.epc, 0x7f20
        kind = 'exc' if self.exc_of(ins) else ins[0]
        self.tags['中断受害者:' + ('延迟槽' if bd else kind)] += 1
        if bd: self.tags['中断受害者:延迟槽里的 ' + kind] += 1

    def emit(self, ins, out=None, execute=True, exc_ok=False):
        pc = self.pc() if out is None else None
        (self.main if out is None else out).append(self.text(ins))
        if not execute:
            return None
        if pc is not None:
            self.n_main += 1
            if ins[0] in (*MD_OPS, 'mthi', 'mtlo'): self.md_pcs.append(pc)
            self.maybe_irq(ins, pc)
        code = self.exc_of(ins)
        if code:
            assert exc_ok and pc is not None, f'生成器意外造出了异常：{self.text(ins)}'
            bd = bool(self.last_exec and self.last_exec[0] == pc - 4 and self.last_exec[1] in JUMPS)
            self.take_exc(code, pc, bd)
            return None
        assert not exc_ok, f'本该出异常却没有：{self.text(ins)}'
        r = self.run(ins, pc)
        self.last_exec = (pc, ins[0]) if pc is not None else None
        return r

    # ---------------- 小工具 ----------------
    def free(self):
        return self.rnd.choice([x for x in POOL if x not in self.no_write])

    def set_reg(self, r, v):
        """把 r 设成 v 的指令（1~2 条）"""
        v &= MASK
        if v >> 16 == 0: return [('ori', r, 0, v)]
        if v & 0xffff == 0: return [('lui', r, v >> 16)]
        return [('lui', r, v >> 16), ('ori', r, r, v & 0xffff)]

    def gap(self, k=None, simple=True):
        for _ in range(self.rnd.choice([0, 0, 1, 2]) if k is None else k):
            self.emit(self.rand_simple() if simple else self.rand_alu())

    def rand_simple(self, allow31=True):
        if self.rnd.random() < 0.05:
            return ('mfc0', self.dst(allow31), self.rnd.choice([12, 13, 14]))
        return super().rand_simple(allow31)

    # ---------------- 生产者多两种：mfc0 EPC、lw Timer PRESET ----------------
    def pick_producer(self, r, old, need_addr):
        if self.rnd.random() < 0.2:
            good = lambda v: v != old and (not need_addr or (v < 0x80 and v % 4 == 0))
            ys = [y for y in [0, 31] + POOL if y != r and good(self.R[y])]
            if ys:
                y = self.rnd.choice(ys)
                if good(self.epc) and self.rnd.random() < 0.3:
                    return None, ('mfc0', r, 14)
                self.tags['生产者:mfc0'] += 1
                return ('mtc0', y, 14), ('mfc0', r, 14)
        return super().pick_producer(r, old, need_addr)

    # ---------------- 一条会出事的指令（连同准备指令） ----------------
    def mk_exc(self):
        """返回 (准备指令列表, 要保护的寄存器, 出事的指令, 标签)"""
        rnd = self.rnd
        kind = rnd.choice(['ov', 'ov', 'align', 'range', 'range', 'tc', 'aovf', 'sys', 'ri'])
        if kind == 'sys':
            return [], set(), ('syscall',), 'Syscall'
        if kind == 'ri':
            op = rnd.choice(FAKE_RI)
            return [], set(), (op,), 'RI:' + op
        if kind == 'ov':
            op = rnd.choice(['add', 'sub', 'addi'])
            while True:
                a = rnd.choice([rnd.randrange(1 << 32), 0x7fffffff, 0x80000000, 0x7fff0000 | rnd.randrange(1 << 16),
                                0x80000000 | rnd.randrange(1 << 16)])
                b = rnd.choice([rnd.randrange(1 << 32), 1, 0xffffffff, 0x7fffffff, 0x80000000])
                imm = rnd.choice([1, 0x7fff, -1, -0x8000, rnd.randrange(-0x8000, 0x8000)])
                sa, sb = s32(a), s32(b)
                v = sa + sb if op == 'add' else sa - sb if op == 'sub' else sa + imm
                if not -(1 << 31) <= v < (1 << 31): break
            s = self.free()
            pre = self.set_reg(s, a)
            if op == 'addi':
                ins = ('addi', self.dst(), s, imm); prot = {s}
            else:
                t = s if (a == b and rnd.random() < 0.5) else self.rnd.choice([x for x in POOL if x not in self.no_write | {s}])
                if t != s: pre += self.set_reg(t, b)
                ins = (op, self.dst(), s, t); prot = {s, t}
            if rnd.random() < 0.3:                                 # 操作数从内存读出来：load → 溢出检测要停一拍
                r = s
                addr = 4 * rnd.randrange(24, 32)
                pre += [('sw', r, addr, 0), ('lw', r, addr, 0)]
            return pre, prot, ins, 'Ov:' + op
        ld = rnd.random() < 0.5
        b = self.free()
        if kind == 'align':
            op = rnd.choice(['lw', 'lh'] if ld else ['sw', 'sh'])
            n = 4 if op[1] == 'w' else 2
            target = 4 * rnd.randrange(0, 32) + rnd.randrange(1, n)
            tag = '不对齐'
        elif kind == 'range':
            op = rnd.choice(LOADS if ld else STORES)
            target = rnd.choice(BAD_RANGE)
            tag = '越界'
        elif kind == 'tc':
            base = rnd.choice(TIMERS)
            op, off = rnd.choice([('lh', 0), ('lh', 4), ('lb', 8), ('lb', 3), ('lw', 2), ('lw', 5)] if ld else
                                 [('sh', 0), ('sh', 4), ('sb', 1), ('sb', 4), ('sw', 8), ('sw', 2)])
            target = base + off
            tag = 'Timer'
        else:
            op = rnd.choice(LOADS if ld else STORES)
            if rnd.random() < 0.5:
                bv = 0x7fff0000 | rnd.randrange(0xff00, 0x10000) & ~3
                imm = rnd.randrange(0x7fffffff - bv + 1, 0x7ffd) + 3 & ~3
            else:
                bv = 0x80000000 | rnd.randrange(0, 0x100) & ~3
                imm = -(rnd.randrange(bv - 0x80000000 + 1, 0x8001) + 3 & ~3)
            ins = (op, self.dst() if ld else self.src(), imm, b)
            return self.set_reg(b, bv), {b}, ins, ('AdEL' if ld else 'AdES') + ':算地址溢出'
        imm = rnd.choice([0, 0, 4, -4, 16, rnd.randrange(-64, 64)])
        ins = (op, self.dst() if ld else self.src(), imm, b)
        return self.set_reg(b, target - imm), {b}, ins, ('AdEL' if ld else 'AdES') + ':' + tag

    def emit_setup(self, pre, prot):
        for x in pre:
            self.emit(x)
        self.no_write |= prot
        self.gap()

    # ---------------- 新的块 ----------------
    def blk_exc(self):
        """准备 → 隔 0~2 条 → 出事 → 尾巴（回来以后马上做的事）"""
        pre, prot, ins, tag = self.mk_exc()
        if self.rnd.random() < 0.2:
            self.emit(('mult', self.src(), self.src()))            # 乘除还在算的时候出事
            tag2 = '前面在乘除'
            self.tags['异常:' + tag2] += 1
        self.emit_setup(pre, prot)
        self.emit(ins, exc_ok=True)
        self.no_write -= prot
        self.tags['异常:' + tag] += 1
        k = self.rnd.random()
        x = self.src()
        if k < 0.2:                                                # 出事那一拍：E 是 lw、D 在等它（stall 和 req 同一拍）
            r = self.free()
            self.emit(('lw', r, 4 * self.rnd.randrange(32), 0))
            self.emit(('addu', self.dst(), r, x))
            self.tags['异常后:lw 紧跟使用'] += 1
        elif k < 0.35:
            self.emit((self.rnd.choice(['mult', 'multu']), x, self.src()))
            self.emit((self.rnd.choice(['mfhi', 'mflo']), self.dst()))
            self.tags['异常后:乘除'] += 1
        elif k < 0.5:
            self.emit(('sw', x, self.mem_addr(), 0))
            self.tags['异常后:sw'] += 1
        elif k < 0.6:
            self.blk_branch()
            self.tags['异常后:分支'] += 1
        elif k < 0.7:
            self.emit(('mtc0', x, 14))
            self.emit(('mfc0', self.dst(), 14))
            self.tags['异常后:mtc0'] += 1

    def addr_after(self, n):
        """从现在起第 n 条主程序指令的地址"""
        return self.pc() + 4 * n

    def mdu_trap(self):
        """一条执行了就会改 HI/LO 的乘除指令（只放在不该执行的位置）"""
        rnd = self.rnd
        if rnd.random() < 0.5:
            hi = rnd.random() < 0.5
            ys = [y for y in POOL if self.R[y] != (self.HI if hi else self.LO)]
            if ys: return ('mthi' if hi else 'mtlo', rnd.choice(ys))
        return (rnd.choice(['mult', 'multu']), rnd.choice(POOL), rnd.choice(POOL))

    def reveal_mdu(self):
        """马上把 HI、LO 打印出来：不该启动的乘除要是启动了，这里就对不上"""
        self.emit(('mfhi', self.free()))
        self.emit(('mflo', self.free()))

    def blk_slot_exc(self):
        """延迟槽里出事：BD = 1，EPC = 跳转的 PC；处理程序回到 $30"""
        rnd = self.rnd
        pre, prot, ins, tag = self.mk_exc()
        self.emit_setup(pre, prot)
        br = rnd.choice(JUMPS)
        x = self.free() if br == 'jr' else None
        n_gap, n_skip = rnd.choice([0, 0, 1]), rnd.choice([0, 1, 2])
        trap = self.mdu_trap() if br != 'jr' and rnd.random() < 0.6 else None   # 槽出事时 E 级那条：乘除，不能启动
        if trap and br in ('beq', 'bne', 'jal'): n_skip = max(n_skip, 1)
        n = (1 if x else 0) + 1 + n_gap + 2 + n_skip               # [ori x] ori $30 [gap] 跳转 槽 [跳过的] Lc
        Lc_addr = self.addr_after(n)
        Lc = self.label('c')
        if x: self.emit(('ori', x, 0, Lc_addr))
        self.emit(('ori', 30, 0, Lc_addr))
        self.no_write |= {x} if x else set()
        for _ in range(n_gap): self.emit(self.rand_alu())
        self.no_write -= {x}
        if br in ('beq', 'bne'):
            s_, t_ = self.src(), self.src()
            if trap and rnd.random() < 0.8:                        # 不跳：E 级才会是跳过的那条
                same = [r for r in [0, 31] + POOL if self.R[r] == self.R[s_]]
                diff = [r for r in [0, 31] + POOL if self.R[r] != self.R[s_]]
                t_ = rnd.choice(diff or [t_]) if br == 'beq' else rnd.choice(same)
            self.emit((br, s_, t_, Lc))
        elif br == 'jal':
            F = self.label('f')
            self.funcs.append([F + ':'] + ([self.text(trap)] if trap else []) + ['jr $31', 'nop'])
            self.emit(('jal', F))
        else:
            self.emit(('jr', x))
        self.emit(ins, exc_ok=True)
        self.no_write -= prot
        for i in range(n_skip):
            self.emit(trap if i == 0 and trap and br != 'jal' else
                      ('ori', rnd.choice(POOL), 0, rnd.randrange(1, 1 << 16)), execute=False)
        self.main.append(Lc + ':')
        assert self.pc() == Lc_addr
        if trap:
            self.reveal_mdu()
            self.tags['延迟槽异常:后面跟着乘除'] += 1
        self.tags['延迟槽异常:' + br] += 1
        self.tags['延迟槽异常:' + tag.split(':')[0]] += 1

    def blk_fetch_exc(self):
        """jr / eret 跳到坏地址：取指 AdEL，EPC = 坏地址；处理程序回到 $30"""
        rnd = self.rnd
        bad = rnd.choice(BAD_FETCH + [self.pc() + 2])
        trap = self.md_pcs and rnd.random() < 0.4
        if trap:                                                   # 坏地址取回来的"冒牌货"是乘除：它不能启动 MDU
            bad = rnd.choice(self.md_pcs) + rnd.randint(1, 3)
        mode = 'jr' if rnd.random() < 0.65 else 'eret'
        x = 0 if bad == 0 and mode == 'jr' and rnd.random() < 0.5 else self.free()
        setup = self.set_reg(x, bad) if x else []
        n_gap1, n_gap2, n_skip = rnd.choice([0, 1, 2]), rnd.choice([0, 1, 2]), rnd.choice([0, 1])
        if mode == 'jr':
            n = 1 + len(setup) + n_gap1 + 2 + n_skip
        else:
            n = 1 + len(setup) + n_gap1 + 1 + n_gap2 + 2 + n_skip
        Lc_addr = self.addr_after(n)
        Lc = self.label('c')
        self.emit(('ori', 30, 0, Lc_addr))
        for s in setup: self.emit(s)
        self.no_write |= {x}
        for _ in range(n_gap1): self.emit(self.rand_alu())
        if mode == 'jr':
            self.emit(('jr', x))
            self.emit(self.rand_simple())                          # 延迟槽照常执行
        else:
            self.emit(('mtc0', x, 14))
            self.no_victim = True
            for _ in range(n_gap2): self.emit(self.rand_alu())
            self.emit(('eret',))
            self.emit(('ori', rnd.choice(POOL), 0, rnd.randrange(1, 1 << 16)), execute=False)   # eret 后面那条作废
            self.no_victim = False
        self.no_write -= {x}
        self.take_exc(ADEL, bad, False)
        for _ in range(n_skip):
            self.emit(('ori', rnd.choice(POOL), 0, rnd.randrange(1, 1 << 16)), execute=False)
        self.main.append(Lc + ':')
        assert self.pc() == Lc_addr
        if trap:
            self.reveal_mdu()
            self.tags['取指异常:冒牌货是乘除'] += 1
        self.tags[f'取指异常:{mode}'] += 1

    def blk_eret(self):
        """正常的 eret：mtc0 EPC 后隔 0~2 条就 eret（要停顿），eret 后面那条不执行"""
        rnd = self.rnd
        x = self.free()
        n_gap1, n_gap2, n_skip = rnd.choice([0, 1]), rnd.choice([0, 0, 1, 2]), rnd.choice([0, 1])
        n = 1 + n_gap1 + 1 + n_gap2 + 2 + n_skip
        L_addr = self.addr_after(n)
        L = self.label('e')
        self.emit(('ori', x, 0, L_addr))
        self.no_write.add(x)
        for _ in range(n_gap1): self.emit(self.rand_alu())
        self.emit(('mtc0', x, 14))
        self.no_victim = True
        for _ in range(n_gap2): self.emit(self.rand_alu())
        self.emit(('eret',))
        self.no_victim = False
        self.no_write.discard(x)
        self.emit(('ori', rnd.choice(POOL), 0, rnd.randrange(1, 1 << 16)), execute=False)
        for _ in range(n_skip):
            self.emit(('ori', rnd.choice(POOL), 0, rnd.randrange(1, 1 << 16)), execute=False)
        self.main.append(L + ':')
        assert self.pc() == L_addr
        self.tags[f'eret:mtc0 后隔 {n_gap2} 条'] += 1

    def blk_c0(self):
        """mtc0 SR / EPC 和 mfc0：mtc0 的 rt 刚被写（转发），mfc0 的结果马上被用"""
        rnd = self.rnd
        r = self.free()
        if rnd.random() < 0.4:
            v = (rnd.randrange(1 << 16) | 0x1001) & ~2
            self.emit(('ori', r, 0, v))
            self.no_write.add(r)
            self.gap(rnd.choice([0, 0, 1]), simple=False)
            self.no_write.discard(r)
            self.emit(('mtc0', r, 12))
            self.tags['cp0:mtc0 SR'] += 1
            reg = 12
        else:
            prep, p = super().pick_producer(r, self.R[r], False)
            if p is None: return
            if prep: self.emit(prep)
            self.emit(p)
            self.no_write.add(r)
            self.gap(rnd.choice([0, 0, 1]), simple=False)
            self.no_write.discard(r)
            self.emit(('mtc0', r, 14))
            self.tags['cp0:mtc0 EPC'] += 1
            reg = 14
        self.gap(rnd.choice([0, 0, 1]), simple=False)
        d = self.free()
        self.emit(('mfc0', d, rnd.choice([reg, 12, 13, 14])))
        self.emit(('addu', self.dst(), d, self.src()))

    def blk_call_c0(self):
        """jal → 函数里 mtc0 $31 存进 EPC → mfc0 取出来 → jr 它返回（jal→mtc0、mfc0→jr 的冒险）"""
        rnd = self.rnd
        F = self.label('f')
        self.emit(('jal', F))
        self.no_write.add(31)
        body = [F + ':']
        if rnd.random() < 0.5:                                     # 延迟槽就是 mtc0：紧挨着 jal
            slot = ('mtc0', 31, 14)
            self.main.append(self.text(slot)); self.run(slot)
        else:
            slot = self.rand_simple(allow31=False)
            self.main.append(self.text(slot)); self.run(slot)
            for _ in range(rnd.choice([0, 1])): self.emit(self.rand_alu(False), body)
            self.emit(('mtc0', 31, 14), body)
        for _ in range(rnd.choice([0, 0, 1])): self.emit(self.rand_alu(False), body)
        ret = self.free()
        self.emit(('mfc0', ret, 14), body)
        self.no_write.add(ret)
        for _ in range(rnd.choice([0, 0, 1, 2])): self.emit(self.rand_alu(False), body)
        self.emit(('jr', ret), body)
        self.emit(self.rand_simple(allow31=False), body)
        self.no_write -= {31, ret}
        self.funcs.append(body)
        self.tags['cp0:jal → mtc0 $31 → mfc0 → jr'] += 1

    def blk_mmio(self):
        """读写 Timer 的 CTRL / PRESET，读 COUNT"""
        rnd = self.rnd
        b = self.free()
        base = rnd.choice(TIMERS)
        self.emit(('ori', b, 0, base))
        self.no_write.add(b)
        self.gap(simple=False)
        for _ in range(rnd.randint(1, 3)):
            k = rnd.random()
            if k < 0.3:
                ys = [y for y in [0] + POOL if not self.R[y] & 1]
                if ys: self.emit(('sw', rnd.choice(ys), 0, b))
            elif k < 0.6:
                self.emit(('sw', self.src(), 4, b))
            else:
                self.emit(('lw', self.dst(), rnd.choice([0, 4, 8]), b))
        self.no_write.discard(b)
        self.tags['Timer:读写'] += 1

    # ---------------- 整个程序 ----------------
    def build(self):
        rnd = self.rnd
        sr = (rnd.randrange(1 << 16) | 0x1001) & ~2
        self.emit(('ori', 1, 0, sr))
        self.emit(('mtc0', 1, 12))
        for r in POOL + [31]:
            self.emit(('lui', r, rnd.randrange(1 << 16)))
            self.emit(('ori', r, r, rnd.randrange(1 << 16)))
        for r in POOL:
            self.emit(('sw', r, self.mem_addr(), 0))
        while len(self.main) < self.size:
            k = rnd.random()
            if k < 0.17:   self.emit(self.rand_simple())
            elif k < 0.33: self.blk_pair()
            elif k < 0.39: self.blk_mem()
            elif k < 0.45: self.blk_branch()
            elif k < 0.50: self.blk_mdu()
            elif k < 0.55: self.blk_call()
            elif k < 0.57: self.blk_call_c0()
            elif k < 0.59: self.blk_loop()
            elif k < 0.75: self.blk_exc()
            elif k < 0.81: self.blk_slot_exc()
            elif k < 0.85: self.blk_fetch_exc()
            elif k < 0.89: self.blk_eret()
            elif k < 0.95: self.blk_c0()
            else:          self.blk_mmio()
        if self.irq_from is not None and self.irq_target is None:
            self.tags['中断:没找到受害者'] += 1
        end = self.label('end')
        lines = self.main + [end + ':', f'beq $0, $0, {end}', 'nop']
        for f in self.funcs:
            lines += f
        n = sum(1 for l in lines if not l.endswith(':'))
        assert n <= 0x460, f'.text 有 {n} 条，会盖住 0x4180'
        return '\n'.join(('' if l.endswith(':') else '    ') + l for l in lines) + '\n' + HANDLER


if __name__ == '__main__':
    import sys
    # python3 core/gen7.py 种子 [条数] > x.asm：第一行写明外部中断的目标 PC，p7judge.py run 认这一行
    g = Gen7(int(sys.argv[1]) if len(sys.argv) > 1 else 1, int(sys.argv[2]) if len(sys.argv) > 2 else 320)
    asm = g.build()
    print(f'# 中断: {g.irq_target:#06x}' if g.irq_target else '# 没有外部中断')
    print(asm, end='')
