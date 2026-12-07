#!/usr/bin/env python3
# P7 测评机（MIPS 微系统：CPU + CP0 + 异常 + 中断 + 两个 Timer）。详细说明见 README.md。
#
#   python3 p7judge.py suite --cpu CPU目录                  32 个定向测试（答案随包带着，不需要 MARS）
#   python3 p7judge.py fuzz  --cpu CPU目录 [-n 300]         随机程序（异常 + 外部中断 + CP0），和 MARS 逐条对拍
#   python3 p7judge.py run   --cpu CPU目录 程序.asm          单个程序，两列对比（也可以给 tests/ 里的一个目录）
#   python3 p7judge.py cross --cpu CPU目录 [-n 100]         课程 P7 版 MARS 交叉核对：两个 MARS 和 CPU 三方逐行比
#   python3 p7judge.py reset --cpu CPU目录 [tests/xxx ...]  运行中复位：每一拍都复位一次，复位后要和从头跑一样
import argparse, os, re, shutil, subprocess, sys
from collections import Counter
from concurrent.futures import ThreadPoolExecutor

TOOL = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(TOOL, 'core'))
from common import GRN, RED, YEL, GRY, CYN, END, norm, first_diff, coverage, impossible, PRODS, SLOTS
from gen7 import Gen7

WORK = os.path.join(TOOL, '_work')
TESTS = os.path.join(TOOL, 'tests')
MARSDIR = os.path.join(TOOL, 'mars')
JOBS = int(os.environ.get('P7_JOBS', os.cpu_count() or 4))
NO_IRQ = 0xffffffff                   # irq.txt 写这个 = 不给外部中断（等同官方普通 tb）


# ================= MARS =================
def jar(env, *names):
    p = os.environ.get(env)
    if p: return os.path.abspath(p)
    for n in names:
        q = os.path.join(MARSDIR, n)
        if os.path.isfile(q): return q
    return None


def ext_jar():
    j = jar('P7_MARS', 'Mars_CO_ext.jar')
    if not j: sys.exit(f'{RED}找不到 Mars_CO_ext.jar：放进 mars/ 目录，或者设环境变量 P7_MARS（见 README）{END}')
    return j


def off_jar():
    j = jar('P7_OFF', 'Mars_p7.jar', 'Mars.jar')
    if not j: sys.exit(f'{RED}找不到课程 P7 版 MARS：改名 Mars_p7.jar 放进 mars/ 目录，或者设环境变量 P7_OFF（见 README）{END}')
    return j


def ri_cl():
    """mars/ri/*.jar：测试用的假指令 ri / rir / rix，MARS 里执行它们 = 触发 RI"""
    d = os.path.join(MARSDIR, 'ri')
    res = []
    for f in sorted(os.listdir(d)) if os.path.isdir(d) else []:
        if f.endswith('.jar'): res += ['cl', os.path.join(d, f)]
    return res


def mars_ext(asm, d, p7irq=None, strict=True):
    """自制参考 MARS（efc = P7 异常/中断）：汇编出 code.txt 的内容，同时跑出答案。
    p7irq = 外部中断在哪条指令之后到来（tb 的 target_pc 前一条）。返回 (机器码行, 答案行, 错误)"""
    t, k = os.path.join(d, 'text.txt'), os.path.join(d, 'ktext.txt')
    for f in (t, k):
        if os.path.exists(f): os.remove(f)
    has_k = re.search(r'^\s*\.ktext', open(asm, encoding='utf-8', errors='ignore').read(), re.M)
    cmd = ['java', '-jar', ext_jar(), 'nc', 'db', 'mc', 'CompactLargeText', 'coL1', 'efc']
    cmd += [f'p7irq={p7irq:#010x}'] if p7irq is not None else []
    cmd += ri_cl() + ['100000', 'dump', '.text', 'HexText', t]
    cmd += ['dump', '0x00004180-0x00006ffc', 'HexText', k] if has_k else []
    r = subprocess.run(cmd + [asm], capture_output=True, text=True)
    junk = [l for l in (r.stdout + '\n' + r.stderr).splitlines()
            if l.strip() and '@' not in l and 'maximum step limit' not in l]
    if not os.path.exists(t) or (strict and (r.returncode or junk)):
        return None, None, '\n'.join(junk) or (r.stdout + r.stderr)
    if junk:
        print(f'{YEL}[MARS] {" / ".join(junk)[:300]}{END}')
    code = open(t).read().split()
    if has_k:
        if len(code) > 0x460:
            return None, None, f'.text 有 {len(code)} 条，盖住了 0x4180 的异常处理程序'
        code += ['00000000'] * (0x460 - len(code)) + open(k).read().split()
    return code, norm(r.stdout.splitlines()), None


def mars_off(asm):
    """课程 P7 版 MARS（ex 模式）+ CoLog7 出答案"""
    r = subprocess.run(['java', '-cp', off_jar() + os.pathsep + MARSDIR, 'CoLog7', 'nc', 'db', 'ex', 'mc', 'LargeText',
                        '100000', asm], capture_output=True, text=True)
    junk = [l for l in (r.stdout + '\n' + r.stderr).splitlines()
            if l.strip() and '@' not in l and 'maximum step limit' not in l]
    return norm(r.stdout.splitlines()), junk


# ================= 编译、仿真 =================
def cpu_sources(cpu):
    res = []
    for f in sorted(os.listdir(cpu)):
        if not f.endswith('.v'): continue
        s = open(os.path.join(cpu, f), encoding='utf-8', errors='ignore').read()
        if re.search(r'^\s*module\s+mips_txt\b', s, re.M): continue    # CPU 目录里自带的 tb 不编
        res.append(os.path.join(cpu, f))
    if not res: sys.exit(f'{RED}{cpu} 里没有 .v{END}')
    return res


def tb_irq():
    # 官方中断 tb：宏观 PC 第一次等于 target_pc 时拉高 interrupt，写 0x7f20 后放下。
    # target_pc 改成从 irq.txt 读，一次编译就能跑所有程序
    tb = open(os.path.join(TOOL, 'tb', 'tb_interrupt.v')).read()
    tb, n = re.subn(r"parameter\s+target_pc\s*=\s*32'h[0-9a-fA-F]+;",
                    'reg [31:0] target_mem [0:0];\n\tinitial $readmemh("irq.txt", target_mem);\n'
                    '\twire [31:0] target_pc = target_mem[0];', tb)
    assert n == 1, 'tb/tb_interrupt.v 里没找到 target_pc'
    return tb


def tb_reset():
    # 官方普通 tb + 运行中复位：+rst=时刻 那一刻拉高 reset 两拍
    tb = open(os.path.join(TOOL, 'tb', 'mips_tb.v')).read()
    tb2 = tb.replace('always #2 clk <= ~clk;',
                     'integer rst_at;\n\tinitial begin\n\t\tif ($value$plusargs("rst=%d", rst_at)) begin\n'
                     '\t\t\t#(rst_at) reset <= 1;\n\t\t\t#8 reset <= 0;\n\t\tend\n\tend\n\n\talways #2 clk <= ~clk;')
    assert tb2 != tb, 'tb/mips_tb.v 里没找到时钟'
    return tb2


def build(cpu, name, tb_text, stop_ns=400000):
    """把 CPU 和 tb 编成 _work/<name>/sim；仿真最多跑 stop_ns（可用 +stop= 改）"""
    for t in ('iverilog', 'vvp'):
        if not shutil.which(t): sys.exit(f'{RED}找不到 {t}（要装 Icarus Verilog）{END}')
    w = os.path.join(WORK, name)
    os.makedirs(w, exist_ok=True)
    open(os.path.join(w, 'tb.v'), 'w').write(tb_text)
    open(os.path.join(w, 'stop.v'), 'w').write(
        'module stop; integer s; initial begin if (!$value$plusargs("stop=%d", s)) s = '
        f'{stop_ns}; #(s) $finish; end endmodule\n')
    sim = os.path.join(w, 'sim')
    r = subprocess.run(['iverilog', '-g2012', '-I', cpu, '-o', sim, '-s', 'mips_txt', '-s', 'stop'] + cpu_sources(cpu)
                       + [os.path.join(w, 'tb.v'), os.path.join(w, 'stop.v')],
                       capture_output=True, text=True, cwd=cpu)          # `include 先找当前目录，所以在 CPU 目录里编译
    if r.returncode:
        print(r.stdout + r.stderr); sys.exit(f'{RED}编译失败{END}')
    return sim


def simulate(sim, d, *plus):
    """在目录 d 里仿真（d 里要有 code.txt，中断版 tb 还要 irq.txt），返回原始输出行"""
    r = subprocess.run(['vvp', '-n', sim] + list(plus), cwd=d, capture_output=True, text=True)
    return r.stdout.splitlines()


def write(path, lines):
    with open(path, 'w') as f:
        f.write('\n'.join(lines) + ('\n' if lines else ''))


def fresh(d):
    if os.path.exists(d): shutil.rmtree(d)
    os.makedirs(d)
    return d


# ================= run：单个程序两列对比 =================
def cmd_run(a):
    d = fresh(os.path.join(WORK, 'run'))
    prog = os.path.abspath(a.prog)
    if os.path.isdir(prog):                                     # tests/ 里的一个定向测试
        for f in ('code.txt', 'irq.txt'): shutil.copy(os.path.join(prog, f), d)
        exp = norm(open(os.path.join(prog, 'expected.txt')).read().splitlines())
        irq = int(open(os.path.join(prog, 'irq.txt')).read().split()[0], 16)
        print(f'{CYN}[run] 定向测试：{os.path.basename(prog)}{END}')
    else:
        src = open(prog, encoding='utf-8', errors='ignore').read()
        m = re.search(r'#\s*中断:\s*(0x[0-9a-fA-F]+)', src)
        irq = int(m.group(1), 16) if m else NO_IRQ
        mm = re.search(r'#\s*MARS中断:\s*(0x[0-9a-fA-F]+)', src)
        p7irq = int(mm.group(1), 16) if mm else (irq - 4 if m else None)
        code, exp, err = mars_ext(prog, d, p7irq, strict=False)
        if code is None: sys.exit(f'{RED}MARS 汇编 / 运行失败：{err}{END}')
        write(os.path.join(d, 'code.txt'), code)
        write(os.path.join(d, 'irq.txt'), [f'{irq:08x}'])
        hand = prog[:-4] + '.expected.txt'
        if os.path.exists(hand):
            exp = norm(open(hand).read().splitlines()); src_name = f'手写的 {os.path.basename(hand)}'
        elif re.search(r'#\s*答案:\s*官方MARS', src):
            exp, junk = mars_off(prog); src_name = '课程 P7 版 MARS（ex 模式）'
            if junk: print(f'{YEL}[官方 MARS] {" / ".join(junk)[:300]}{END}')
        else:
            src_name = 'Mars_CO_ext（efc' + (f'，p7irq={p7irq:#x}' if p7irq is not None else '') + '）'
        print(f'{CYN}[run] 程序：{a.prog}    答案：{src_name}{END}')
    if irq != NO_IRQ:
        print(f'{CYN}[run] 外部中断：宏观 PC 第一次等于 {irq:#010x} 时拉高 interrupt{END}')
    sim = build(os.path.abspath(a.cpu), 'build_run', tb_irq())
    out = [l for l in simulate(sim, d) if '@' in l]
    write(os.path.join(d, 'expected.txt'), exp)
    write(os.path.join(d, 'out.txt'), out)
    print(f'{GRY}[run] 机器码、答案、CPU 输出都在 {d}{END}', flush=True)
    subprocess.run([sys.executable, os.path.join(TOOL, 'core', 'compare.py'),
                        os.path.join(d, 'expected.txt'), os.path.join(d, 'out.txt')])
    sys.exit(0 if norm(out) == exp else 1)


# ================= suite：定向测试 =================
def cmd_suite(a):
    cpu = os.path.abspath(a.cpu)
    sim = build(cpu, 'build_suite', tb_irq())
    names = sorted(x for x in os.listdir(TESTS) if os.path.isfile(os.path.join(TESTS, x, 'code.txt')))
    base = fresh(os.path.join(WORK, 'suite'))

    def one(name):
        d = os.path.join(base, name); os.makedirs(d)
        for f in ('code.txt', 'irq.txt'): shutil.copy(os.path.join(TESTS, name, f), d)
        out = norm(simulate(sim, d))
        exp = norm(open(os.path.join(TESTS, name, 'expected.txt')).read().splitlines())
        if out == exp: return name, True, len(exp), ''
        i = first_diff(exp, out)
        return name, False, len(exp), (f'第 {i + 1} 行  答案 {exp[i] if i < len(exp) else "(结束)"}'
                                       f'  你的 {out[i] if i < len(out) else "(结束)"}')

    bad = []
    with ThreadPoolExecutor(max_workers=JOBS) as ex:
        for name, good, n, info in ex.map(one, names):
            if not good: bad.append(name)
            print(f'{GRN + "一致" if good else RED + "不同"}{END}  {name}（{n} 行）{"  " + info if info else ""}', flush=True)
    if bad:
        print(f'{RED}定向测试：{len(names) - len(bad)}/{len(names)} 一致。看两列对比：'
              f'python3 p7judge.py run --cpu {a.cpu} tests/{bad[0]}{END}')
    else:
        print(f'{GRN}定向测试：{len(names)}/{len(names)} 全部一致{END}')
    sys.exit(1 if bad else 0)


# ================= fuzz：随机程序 =================
def cmd_fuzz(a):
    cpu = os.path.abspath(a.cpu)
    sim = build(cpu, 'build_fuzz', tb_irq())
    base = fresh(os.path.join(WORK, 'fuzz'))
    fail = os.path.join(WORK, 'fail'); os.makedirs(fail, exist_ok=True)
    seeds = [a.seed] if a.seed is not None else list(range(a.start, a.start + a.n))

    def one(seed):
        g = Gen7(seed, a.size)
        asm = g.build()
        if g.irq_target:
            asm = f'# 中断: {g.irq_target:#06x}\n' + asm
        d = os.path.join(base, f's{seed}'); os.makedirs(d)
        p = os.path.join(d, 'test.asm'); open(p, 'w').write(asm)
        code, exp, err = mars_ext(p, d, g.irq_target - 4 if g.irq_target else None)
        if code is None:
            return seed, 'mars', err, g, asm
        write(os.path.join(d, 'code.txt'), code)
        write(os.path.join(d, 'irq.txt'), [f'{g.irq_target or NO_IRQ:08x}'])
        out = norm(simulate(sim, d))
        if out == exp:
            shutil.rmtree(d)
            return seed, 'ok', len(exp), g, None
        i = first_diff(exp, out)
        return seed, 'diff', (i, exp[i] if i < len(exp) else '(答案到此结束)',
                              out[i] if i < len(out) else '(你的 CPU 到此结束)', len(exp), len(out)), g, asm

    print(f'{CYN}[fuzz] CPU：{cpu}{END}')
    print(f'{CYN}[fuzz] 随机程序 {len(seeds)} 个，每个约 {a.size} 条指令（含异常、外部中断、CP0），和 MARS 逐条对拍{END}')
    cov, zero, tags = Counter(), Counter(), Counter()
    ok = bad = lines = irqs = 0
    with ThreadPoolExecutor(max_workers=JOBS) as ex:
        for done, (seed, st, info, g, asm) in enumerate(ex.map(one, seeds), 1):
            coverage(g.trace, cov, zero)
            tags.update(g.tags)
            irqs += g.irq_target is not None
            if st == 'ok':
                ok += 1; lines += info
            else:
                bad += 1
                open(os.path.join(fail, f'seed_{seed}.asm'), 'w').write(asm)
                if st == 'mars':
                    print(f'{YEL}  seed {seed}: MARS 报错（生成器的问题，不是 CPU）：{info.strip()[:300]}{END}')
                else:
                    k, e, o, ne, no = info
                    print(f'{RED}  seed {seed}: 第 {k + 1} 行不同   答案 {e}   你的 {o}   （共 {ne} / {no} 行）{END}')
            if done % 50 == 0:
                print(f'{GRY}  … {done}/{len(seeds)}{END}', flush=True)

    print(f'\n{CYN}异常 / 中断覆盖（次数）{END}')
    groups = {}
    for k, v in tags.items():
        groups.setdefault(k.split(':')[0], []).append((k.split(':', 1)[1], v))
    for gname in sorted(groups):
        items = sorted(groups[gname], key=lambda p: -p[1])
        print(f'  {gname:8} ' + '  '.join(f'{k} {v}' for k, v in items))
    print(f'  {"中断":8} {irqs} 个程序有外部中断')

    print(f'\n{CYN}冒险覆盖：每格 = 该组合被测到的次数（隔 1/2/3 条，1 = 紧挨着）{END}')
    print(f'{"":10}' + ''.join(f'{p:>13}' for p in PRODS))
    holes = []
    for s in SLOTS:
        row = f'{s:10}'
        for p in PRODS:
            cells = []
            for dd in (1, 2, 3):
                if impossible(p, s, dd): cells.append('-'); continue
                c = cov[(p, s, dd)]
                if c == 0: holes.append(f'{p}→{s}@{dd}')
                cells.append(str(min(c, 999)))
            row += f'{"/".join(cells):>13}'
        print(row)
    print(f'{YEL}  没测到的组合：{", ".join(holes)}{END}' if holes else f'{GRN}  所有可能的组合都测到了{END}')

    print()
    if bad == 0:
        print(f'{GRN}全部通过：{ok} 个程序，共 {lines} 行写入全部一致{END}')
    else:
        print(f'{RED}{bad} 个程序不一致（通过 {ok} 个）。失败的程序存在 _work/fail/，看两列对比：\n'
              f'  python3 p7judge.py run --cpu {a.cpu} _work/fail/seed_N.asm{END}')
    sys.exit(1 if bad else 0)


# ================= cross：课程 P7 版 MARS 交叉核对 =================
def cmd_cross(a):
    cpu = os.path.abspath(a.cpu)
    ext_jar(); off_jar()
    sim = build(cpu, 'build_cross', tb_irq())
    base = fresh(os.path.join(WORK, 'cross'))
    fail = os.path.join(WORK, 'cross_fail'); os.makedirs(fail, exist_ok=True)

    def one(seed):
        # 课程 MARS 不能模拟外部中断、不认 RI 假指令：不给外部中断，ri/rir/rix 换成 syscall（处理程序对两者一样：EPC + 4）
        asm = re.sub(r'(?m)^(\s+)(ri|rir|rix)\b.*$', r'\1syscall', Gen7(seed, a.size).build())
        d = os.path.join(base, f's{seed}'); os.makedirs(d)
        p = os.path.join(d, 'test.asm'); open(p, 'w').write(asm)
        code, ext, err = mars_ext(p, d)
        if code is None: return seed, 'mars', f'自制 MARS：{err[:200]}', asm
        off, junk = mars_off(p)
        if junk: return seed, 'mars', f'课程 MARS：{" / ".join(junk)[:200]}', asm
        write(os.path.join(d, 'code.txt'), code)
        write(os.path.join(d, 'irq.txt'), [f'{NO_IRQ:08x}'])
        out = norm(simulate(sim, d))
        if ext == off == out:
            shutil.rmtree(d)
            return seed, 'ok', len(off), None
        info = []
        for name, x in (('自制 MARS', ext), ('CPU', out)):
            if x != off:
                i = first_diff(off, x)
                info.append(f'课程 MARS ≠ {name}：第 {i + 1} 行 {off[i] if i < len(off) else "(结束)"} / '
                            f'{x[i] if i < len(x) else "(结束)"}')
        return seed, 'diff', '；'.join(info), asm

    ok = bad = lines = 0
    print(f'{CYN}[cross] 随机程序 {a.n} 个：课程 P7 版 MARS、Mars_CO_ext、CPU 三方逐行比（不给外部中断）{END}')
    with ThreadPoolExecutor(max_workers=JOBS) as ex:
        for done, (seed, st, info, asm) in enumerate(ex.map(one, range(a.start, a.start + a.n)), 1):
            if st == 'ok':
                ok += 1; lines += info
            else:
                bad += 1
                open(os.path.join(fail, f'seed_{seed}.asm'), 'w').write(asm)
                print(f'{RED if st == "diff" else YEL}  seed {seed}: {info}{END}', flush=True)
            if done % 50 == 0:
                print(f'{GRY}  … {done}/{a.n}{END}', flush=True)
    print(f'{GRN if bad == 0 else RED}交叉核对：{ok} 个程序三方一致（共 {lines} 行写入），{bad} 个不一致{END}')
    sys.exit(1 if bad else 0)


# ================= reset：运行中复位 =================
def cmd_reset(a):
    cpu = os.path.abspath(a.cpu)
    sim = build(cpu, 'build_reset', tb_reset(), stop_ns=600000)
    if a.tests:
        progs = [os.path.abspath(t) for t in a.tests]
    else:       # 默认：不带外部中断的定向测试（官方中断 tb 只触发一次，复位后不会再来），跳过 4096 条的那个
        progs = [os.path.join(TESTS, x) for x in sorted(os.listdir(TESTS))
                 if open(os.path.join(TESTS, x, 'irq.txt')).read().strip().lower() == 'ffffffff'
                 and sum(1 for _ in open(os.path.join(TESTS, x, 'code.txt'))) < 4000]
    base = fresh(os.path.join(WORK, 'reset'))

    def run(d, rst=None, stop=600000):
        res = []
        for l in simulate(sim, d, f'+stop={stop}', *([f'+rst={rst}'] if rst is not None else [])):
            m = re.match(r'\s*(\d+)\s*@(.*)$', l)
            if m: res.append((int(m.group(1)), '@' + m.group(2).strip()))
        return sorted(res, key=lambda p: (p[0], '*' in p[1]))    # 同一时刻 $ 行在前（W 级那条更老）

    total_bad = 0
    for p in progs:
        name = os.path.basename(p.rstrip('/'))
        d = os.path.join(base, name); os.makedirs(d)
        shutil.copy(os.path.join(p, 'code.txt'), d)
        full = run(d)
        ref = [s for _, s in full]
        last = full[-1][0] if full else 100

        def at(t):
            res = run(d, t, t + last + 400)              # 复位后再跑完整一遍（多留 100 拍）就停
            before = [s for tt, s in res if tt <= t + 8]
            after = [s for tt, s in res if tt > t + 8]
            return t, before == ref[:len(before)] and after == ref, len(before), len(after)

        points = list(range(22, last + 8, 4 * a.step))   # 每拍（4ns）一次，从第一次复位放开后开始
        with ThreadPoolExecutor(max_workers=JOBS) as ex:
            res = list(ex.map(at, points))
        bads = [r for r in res if not r[1]]
        for t, _, nb, na in bads[:3]:
            print(f'{RED}  {name}: 第 {t} ns 复位后不一致（复位前 {nb} 行，复位后 {na}/{len(ref)} 行）{END}')
        total_bad += len(bads)
        print(f'{GRN if not bads else RED}{name}: 复位点 {len(points)} 个，'
              f'{"全部一致" if not bads else f"{len(bads)} 个不一致"}{END}（完整输出 {len(ref)} 行）', flush=True)
    print(f'{GRN}运行中复位：全部一致{END}' if total_bad == 0 else f'{RED}运行中复位：{total_bad} 个复位点不一致{END}')
    sys.exit(1 if total_bad else 0)


def main():
    ap = argparse.ArgumentParser(description='P7 测评机，详细说明见 README.md')
    sub = ap.add_subparsers(dest='cmd', required=True)
    p = sub.add_parser('suite', help='32 个定向测试'); p.set_defaults(f=cmd_suite)
    p = sub.add_parser('fuzz', help='随机程序和 MARS 对拍'); p.set_defaults(f=cmd_fuzz)
    p.add_argument('-n', type=int, default=300, help='程序个数（默认 300）')
    p.add_argument('--start', type=int, default=1, help='种子从几开始（默认 1）')
    p.add_argument('--seed', type=int, help='只跑这一个种子（复现失败用例）')
    p.add_argument('--size', type=int, default=320, help='每个程序大约几条指令（默认 320，不超过约 900）')
    p = sub.add_parser('run', help='单个程序两列对比'); p.set_defaults(f=cmd_run)
    p.add_argument('prog', help='.asm 文件，或 tests/ 里的一个目录')
    p = sub.add_parser('cross', help='课程 P7 版 MARS 交叉核对'); p.set_defaults(f=cmd_cross)
    p.add_argument('-n', type=int, default=100, help='程序个数（默认 100）')
    p.add_argument('--start', type=int, default=1)
    p.add_argument('--size', type=int, default=320)
    p = sub.add_parser('reset', help='运行中复位'); p.set_defaults(f=cmd_reset)
    p.add_argument('tests', nargs='*', help='tests/ 里的目录（默认：所有不带外部中断的）')
    p.add_argument('--step', type=int, default=1, help='每隔几拍复位一次（默认 1）')
    for p in sub.choices.values():
        p.add_argument('--cpu', required=True, help='CPU 源码目录（顶层模块 mips，官方 P7 端口）')
    a = ap.parse_args()
    a.f(a)


if __name__ == '__main__':
    main()
