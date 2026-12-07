#!/usr/bin/env python3
# Pre 模拟卷 09272026 · 参考模型与对拍。做题时不要打开。
#   python3 _对拍.py T1 [sokoban.circ]     卷一 Logisim
#   python3 _对拍.py T2 [hhmm.v]           卷一 Verilog
#   python3 _对拍.py T3 [saddle.asm]       卷一 MIPS
#   python3 _对拍.py T4 [lock.circ]        卷二 Logisim
#   python3 _对拍.py T5 [rise.v]           卷二 Verilog
#   python3 _对拍.py T6 [josephus.asm]     卷二 MIPS
import os, random, re, subprocess, sys
from pathlib import Path

HERE    = Path(__file__).resolve().parent
MARS    = os.environ.get('CO_MARS_JAR', '/Applications/Mars.jar')
LOGISIM = os.environ.get('CO_LOGISIM_271', '/Applications/Logisim.app/Contents/Resources/logisim.jar')
BUILD   = HERE / '_build'
random.seed(int(os.environ.get('SEED', '20260927')))

# ================================================================ 参考模型
def ref_T1(steps):
    """steps: [dict(rst,en,dir,ip,ib,wall)] -> [dict(p,b,res)]"""
    p = b = 0; out = []
    for s in steps:
        if s['rst']:   p, b, res = s['ip'], s['ib'], 0
        elif not s['en']: res = 0
        else:
            assert not s['wall'] & (1 << p | 1 << b), '题面保证：人和箱子所在格没有墙'
            d = 1 if s['dir'] else -1
            t = p + d
            if not 0 <= t <= 7 or s['wall'] >> t & 1: res = 3
            elif t != b: p, res = t, 1
            else:
                u = b + d
                if not 0 <= u <= 7 or s['wall'] >> u & 1: res = 3
                else: p, b, res = t, u, 2
        out.append(dict(p=p, b=b, res=res))
    return out

def is_digit(c): return 48 <= c <= 57

def ref_T2(steps):
    """steps: [(reset, ch)] -> [(hit, cnt)]"""
    hist, hit, cnt, out = [], 0, 0, []
    for rst, ch in steps:
        if rst: hist, hit, cnt = [], 0, 0
        else:
            hist.append(ch); w = hist[-5:]
            hit = int(len(w) == 5 and all(is_digit(w[i]) for i in (0, 1, 3, 4)) and w[2] == 58
                      and (w[0]-48)*10 + w[1]-48 <= 23 and (w[3]-48)*10 + w[4]-48 <= 59
                      and (len(hist) < 6 or not is_digit(hist[-6])))
            cnt = (cnt + hit) & 255
        out.append((hit, cnt))
    return out

def ref_T3(n, m, g):
    if not (1 <= n <= 10 and 1 <= m <= 10): return 'Invalid'
    pts = [(i, j) for i in range(n) for j in range(m)
           if g[i][j] == min(g[i]) and g[i][j] == max(g[r][j] for r in range(n))]
    return '\n'.join([str(len(pts))] + ['%d %d %d' % (i+1, j+1, g[i][j]) for i, j in pts])

PWD = [1, 2, 1, 1, 2, 1]
def ref_T4(steps):
    """steps: [dict(rst,en,key)] -> [dict(led,open,cnt)]"""
    led = op = cnt = 0; out = []
    for s in steps:
        if s['rst']: led = op = cnt = 0
        elif not s['en']: op = 0
        else:
            h = PWD[:led] + [s['key']]
            if h == PWD: led, op, cnt = 0, 1, min(cnt+1, 7)
            else:
                op = 0
                led = next(L for L in range(len(h), -1, -1) if h[len(h)-L:] == PWD[:L])
        out.append(dict(led=led, open=op, cnt=cnt))
    return out

def ref_T5(v):
    seg = [(v >> 4*i) & 15 for i in range(8)]
    bl, bp = 0, 0
    for s in range(8):
        L = 1
        while s + L < 8 and seg[s+L] > seg[s+L-1]: L += 1
        if L > bl: bl, bp = L, s
    out = 0
    for k in range(bl): out |= seg[bp+bl-1-k] << 4*(bp+k)
    return out, bl, bp

def ref_T6(n, k):
    if not (1 <= n <= 100 and 1 <= k <= 1000): return 'Invalid'
    ring, st, d, order = list(range(1, n+1)), 0, 1, []
    while ring:
        pos = (st + d*(k-1)) % len(ring)
        order.append(ring.pop(pos))
        d = -d
        if ring: st = (pos - 1) % len(ring) if d < 0 else pos % len(ring)
    return '\n'.join(map(str, order))

# ================================================================ 测试数据
def cases_T1():
    def S(rst=0, en=1, dir=1, ip=0, ib=0, wall=0): return dict(rst=rst, en=en, dir=dir, ip=ip, ib=ib, wall=wall)
    R = lambda ip, ib, w=0: S(rst=1, en=0, ip=ip, ib=ib, wall=w)
    yield [R(1,3), S(dir=1), S(dir=1,wall=0x80), S(dir=1,wall=0x40), S(dir=0), S(en=0,dir=1),
           S(dir=0), S(dir=0), S(dir=1)]
    yield [R(0,1)] + [S(dir=1)]*8                                   # 一直推到右边界
    yield [R(7,6)] + [S(dir=0)]*8                                   # 一直推到左边界
    yield [R(0,5)] + [S(dir=0)]*2 + [S(dir=1, wall=0x10)]*4 + [S(dir=1)]*4   # 左边界、墙挡人
    yield [R(2,3), S(dir=1, wall=0x10), S(dir=1, wall=0x20), S(dir=1)]       # 墙挡箱子
    yield [R(4,1), S(dir=0), S(dir=0), S(dir=0), S(dir=0), R(5,6), S(dir=1)]  # 中途复位
    yield [R(3,4), S(en=0,dir=1), S(en=0,dir=0), S(dir=1,en=1,wall=0x01)]
    yield [R(6,7), S(dir=1), S(dir=0), S(dir=1)]
    yield [R(1,0), S(dir=0), S(dir=1), S(dir=0, wall=0x02)]
    for _ in range(40):
        ip, ib = random.sample(range(8), 2)
        steps = [R(ip, ib, random.getrandbits(8))]
        p, b = ip, ib
        for _ in range(random.randint(8, 30)):
            if random.random() < .05:
                p, b = random.sample(range(8), 2); steps.append(R(p, b, random.getrandbits(8))); continue
            w = random.getrandbits(8) & random.getrandbits(8) & ~(1 << p | 1 << b) & 255
            steps.append(S(en=int(random.random() < .9), dir=random.randrange(2), wall=w,
                           ip=random.randrange(8), ib=random.randrange(8)))
            st = ref_T1(steps)[-1]; p, b = st['p'], st['b']
        yield steps

def cases_T2():
    enc = lambda s: [ord(c) for c in s]
    def seq(*parts):                  # 'R' 表示复位一拍
        out = []
        for p in parts:
            out += [(1, 0)] if p == 'R' else [(0, c) for c in enc(p)]
        return out
    yield seq('R', '12:34')
    yield seq('R', '12:34:56:78')
    yield seq('R', 'a23:59b00:00x')
    yield seq('R', '24:00 23:60 19:59 20:00 09:05 9:05')
    yield seq('R', '123:45 1:234 12:3 12:345')
    yield seq('R', '1', 'R', '12:34', 'R', '9', 'R', '09:30')   # 复位清空历史
    yield seq('R', '::12::12:12:12:')
    yield seq('R', '00:0000:00', ' 00:00')
    yield seq('R', '19:99', '0 19:5', '9')
    yield seq('R', 'x', 'R', '/2:34 ;2:34 2:3/ 2:34:', '\x00', '12:34')
    for _ in range(40):
        s = seq('R')
        for _ in range(random.randint(20, 80)):
            if random.random() < .02: s.append((1, 0)); continue
            c = random.choice('0123456789:::' * 3 + 'ab /;' + '012' * 4)
            s.append((0, ord(c)))
        yield s
    # 随机合法时刻串密集拼接
    for _ in range(20):
        s = seq('R')
        for _ in range(random.randint(5, 15)):
            t = '%02d:%02d' % (random.randint(0, 29), random.randint(0, 69))
            s += seq(t + random.choice(['', ':', ' ', '1', 'a']))
        yield s

def cases_T3():
    yield 3, 3, [[1,2,3],[4,5,6],[7,8,9]]
    yield 2, 3, [[5,5,5],[5,5,5]]
    yield 3, 3, [[3,1,2],[9,8,7],[6,5,4]]
    yield 2, 2, [[1,2],[2,1]]
    yield 1, 1, [[-7]]
    yield 1, 5, [[3,1,4,1,5]]
    yield 5, 1, [[3],[1],[4],[1],[5]]
    yield 0, 3, []
    yield 3, 0, []
    yield 11, 2, []
    yield 2, 11, []
    yield -3, 5, []
    yield 10, 10, [[(i*7 + j*3) % 11 - 5 for j in range(10)] for i in range(10)]
    yield 10, 10, [[4]*10 for _ in range(10)]
    yield 2, 4, [[-10000, 10000, -10000, 0], [-10000, -10000, -10000, -10000]]
    for _ in range(40):
        n, m = random.randint(1, 10), random.randint(1, 10)
        hi = random.choice([1, 2, 3, 10000])
        g = [[random.randint(-hi, hi) for _ in range(m)] for _ in range(n)]
        if random.random() < .5:              # 植入一个鞍点
            i, j = random.randrange(n), random.randrange(m)
            v = random.randint(-hi, hi)
            for jj in range(m): g[i][jj] = max(g[i][jj], v)
            for ii in range(n): g[ii][j] = min(g[ii][j], v)
            g[i][j] = v
        yield n, m, g

def cases_T4():
    def S(key, en=1, rst=0): return dict(rst=rst, en=en, key=key)
    R = S(0, 0, 1)
    ks = lambda s: [S(int(c)) for c in s]
    yield [R] + ks('121121')
    yield [R] + ks('121121121121')                       # 成功后必须清空
    yield [R] + ks('11211211') + ks('2121')
    yield [R] + ks('1212112121')
    yield [R] + ks('12111211212') + ks('121121')
    yield [R] + ks('1211') + [S(2, 0), S(1, 0)] + ks('21')   # en=0 期间保持
    yield [R] + ks('12112') + [R] + ks('1') + ks('121121')
    yield [R] + ks('121121') * 9 + ks('0') + ks('121121')   # 计数饱和
    yield [R] + ks('1210121121' + '3121121' + '1211221121121')
    for _ in range(40):
        st = [R]
        for _ in range(random.randint(20, 80)):
            if random.random() < .02: st.append(R); continue
            if random.random() < .08: st += ks('121121'); continue
            st.append(S(random.choice([1, 1, 1, 2, 2, 0, 3]), en=int(random.random() < .9)))
        yield st

def cases_T5():
    for v in (0x76543210, 0x01234567, 0x00000000, 0xFFFFFFFF, 0x12121212, 0x89AB0123,
              0x21212121, 0x0F0F0F0F, 0x5678_1234, 0x1234_5678, 0xFEDCBA98, 0x13243546,
              0x00001234, 0x43210000, 0xAAAA1234, 0x98765432, 0x10000000, 0x00000001):
        yield v
    for _ in range(400): yield random.getrandbits(32)
    for _ in range(400):                         # 小值域，逼出等长并列
        yield sum(random.choice([0, 1, 2, 3, 4]) << 4*i for i in range(8))

def cases_T6():
    for n, k in [(5, 2), (1, 1), (1, 1000), (2, 1), (2, 2), (3, 1), (7, 3), (10, 10),
                 (6, 13), (100, 1), (100, 1000), (100, 7), (99, 100),
                 (0, 5), (101, 3), (5, 0), (5, 1001), (-1, 1)]:
        yield n, k
    for _ in range(30): yield random.randint(1, 100), random.randint(1, 1000)

# ================================================================ 运行器
def sim_prepare():
    BUILD.mkdir(exist_ok=True)
    src = HERE.parent / 'logisim' / '_tools' / 'Sim.java'
    if not (BUILD/'Sim.class').exists() or (BUILD/'Sim.class').stat().st_mtime < src.stat().st_mtime:
        subprocess.run(['javac', '-nowarn', '-cp', LOGISIM, '-d', str(BUILD), str(src)], check=True)

def run_logisim(circ, name, cases, ref, ins, outs, widths):
    sim_prepare()
    bad = 0
    for i, steps in enumerate(cases, 1):
        script = ['SET clk 0']
        for s in steps:
            script += ['SET %s %d' % (k, s[k]) for k in ins] + ['SET clk 1', 'SHOW', 'SET clk 0']
        p = subprocess.run(['java', '-Djava.awt.headless=true', '-cp', f'{BUILD}:{LOGISIM}', 'Sim', circ, name],
                           input='\n'.join(script) + '\n', capture_output=True, text=True, timeout=180)
        if '!! no pin' in p.stdout or 'NO CIRCUIT' in p.stdout:
            print('引脚或电路名不对：\n' + '\n'.join(l for l in p.stdout.splitlines() if '!!' in l or 'NO' in l)[:400])
            return 1
        rows = [l for l in p.stdout.splitlines() if '=' in l]
        if len(rows) != len(steps):
            print(f'#{i} ✗ 仿真输出行数不对（{len(rows)}/{len(steps)}）\n{p.stdout[:400]}{p.stderr[:400]}')
            return 1
        for k, (line, e) in enumerate(zip(rows, ref(steps)), 1):
            d = dict(kv.split('=') for kv in re.split(r'\s{2,}', line.strip()) if '=' in kv)
            got = {o: d.get(o, '?').replace(' ', '') for o in outs}
            exp = {o: format(e[o], '0%db' % widths[o]) for o in outs}
            if got != exp:
                s = steps[k-1]
                print(f'#{i} 第 {k} 个时钟沿 ✗  ' + ' '.join(f'{x}={s[x]:0{widths[x]}b}' for x in ins))
                print('    期望 ' + ' '.join(f'{o}={exp[o]}' for o in outs) +
                      '   实得 ' + ' '.join(f'{o}={got[o]}' for o in outs))
                hist = steps[max(0, k-8):k-1]
                if hist: print('    （之前几拍输入：' + ' | '.join(' '.join(f'{x}={s[x]}' for x in ins) for s in hist) + '）')
                bad += 1
                break
        if bad >= 5: print('...先修这几组'); break
    return bad

def run_T1(circ):
    W = dict(rst=1, en=1, dir=1, ip=3, ib=3, wall=8, p=3, b=3, res=2)
    return run_logisim(circ, 'sokoban', cases_T1(), ref_T1, ['rst', 'en', 'dir', 'ip', 'ib', 'wall'], ['p', 'b', 'res'], W)

def run_T4(circ):
    W = dict(rst=1, en=1, key=2, led=3, open=1, cnt=3)
    return run_logisim(circ, 'lock', cases_T4(), ref_T4, ['rst', 'en', 'key'], ['led', 'open', 'cnt'], W)

def iverilog(src, tb, work, vec):
    work.mkdir(parents=True, exist_ok=True)
    (work/'vec.hex').write_text('\n'.join(vec) + '\n')
    (work/'tb.v').write_text(tb)
    c = subprocess.run(['iverilog', '-o', 'a.out', 'tb.v', str(Path(src).resolve())], cwd=work, capture_output=True, text=True)
    if c.returncode:
        print('编译失败：\n' + c.stdout + c.stderr); return None
    r = subprocess.run(['vvp', 'a.out'], cwd=work, capture_output=True, text=True, timeout=120)
    return [l for l in r.stdout.splitlines() if l.startswith('@')]

TB2 = r'''`timescale 1ns/1ps
module tb;
  reg [8:0] mem [0:%d];
  reg clk = 0, reset = 0; reg [7:0] in = 0; wire hit; wire [7:0] cnt; integer i;
  hhmm u(.clk(clk), .reset(reset), .in(in), .hit(hit), .cnt(cnt));
  initial begin
    $readmemh("vec.hex", mem);
    for (i = 0; i <= %d; i = i + 1) begin
      {reset, in} = mem[i]; #5 clk = 1; #1 $display("@ %%0d %%0d", hit, cnt); #4 clk = 0;
    end
    $finish;
  end
endmodule
'''

def run_T2(src):
    bad = 0
    for i, steps in enumerate(cases_T2(), 1):
        lines = iverilog(src, TB2 % (len(steps)-1, len(steps)-1), BUILD/'t2', ['%03x' % (r << 8 | c) for r, c in steps])
        if lines is None: return 1
        if len(lines) != len(steps): print(f'仿真输出行数不对（{len(lines)}/{len(steps)}）'); return 1
        text = ''.join('^' if r else (chr(c) if 32 <= c < 127 else '?') for r, c in steps)
        for k, (line, (eh, ec)) in enumerate(zip(lines, ref_T2(steps)), 1):
            _, h, c = line.split()
            if (h, c) != (str(eh), str(ec)):
                r, ch = steps[k-1]
                print(f'#{i} 第 {k} 个时钟沿 ✗  ' + ('reset=1' if r else f"in='{chr(ch) if 32<=ch<127 else '?'}'({ch})"))
                print(f'    期望 hit={eh} cnt={ec}   实得 hit={h} cnt={c}')
                print(f'    输入串（^ 为复位）：{text[:k]}◀')
                bad += 1; break
        if bad >= 5: print('...先修这几组'); break
    return bad

TB5 = r'''`timescale 1ns/1ps
module tb;
  reg [31:0] mem [0:%d];
  reg [31:0] in; wire [31:0] out; wire [3:0] len; wire [2:0] pos; integer i;
  rise u(.in(in), .out(out), .len(len), .pos(pos));
  initial begin
    $readmemh("vec.hex", mem);
    for (i = 0; i <= %d; i = i + 1) begin
      in = mem[i]; #1 $display("@ %%h %%0d %%0d", out, len, pos);
    end
    $finish;
  end
endmodule
'''

def run_T5(src):
    vecs = list(cases_T5())
    lines = iverilog(src, TB5 % (len(vecs)-1, len(vecs)-1), BUILD/'t5', ['%08x' % v for v in vecs])
    if lines is None: return 1
    if len(lines) != len(vecs): print(f'仿真输出行数不对（{len(lines)}/{len(vecs)}）'); return 1
    bad = 0
    for v, line in zip(vecs, lines):
        _, o, l, p = line.split()
        eo, el, ep = ref_T5(v)
        if (o.lower(), l, p) != ('%08x' % eo, str(el), str(ep)):
            print(f"✗ in=32'h{v:08X}  期望 out=32'h{eo:08X} len={el} pos={ep}   实得 out=32'h{o.upper()} len={l} pos={p}")
            bad += 1
            if bad >= 8: print('...先修这几组'); break
    return bad

def mars(asm, nums):
    try:
        p = subprocess.run(['java', '-jar', MARS, 'nc', 'sm', asm], input='\n'.join(map(str, nums)) + '\n',
                           capture_output=True, text=True, timeout=60)
    except subprocess.TimeoutExpired:
        return None
    return (p.stdout + p.stderr).strip()

def run_mips(asm, cases, feed, ref, show):
    bad = 0
    for i, c in enumerate(cases, 1):
        exp, got = ref(*c), mars(asm, feed(*c))
        if got != exp:
            print(f'#{i} ✗  {show(*c)}' + ('  （超时）' if got is None else ''))
            print('    期望 ' + exp.replace('\n', ' / ')[:300])
            print('    实得 ' + (got or '').replace('\n', ' / ')[:300])
            bad += 1
            if bad >= 5: print('...先修这几组'); break
    return bad

def run_T3(asm):
    feed = lambda n, m, g: [n, m] + ([x for r in g for x in r] if 1 <= n <= 10 and 1 <= m <= 10 else [])
    show = lambda n, m, g: f'n={n} m={m} ' + ' '.join(' '.join(map(str, r)) + ' |' for r in g)[:160]
    return run_mips(asm, cases_T3(), feed, ref_T3, show)

def run_T6(asm):
    return run_mips(asm, cases_T6(), lambda n, k: [n, k], ref_T6, lambda n, k: f'n={n} k={k}')

DEFAULT = {'T1': 'sokoban.circ', 'T2': 'hhmm.v', 'T3': 'saddle.asm',
           'T4': 'lock.circ', 'T5': 'rise.v', 'T6': 'josephus.asm'}

def main():
    which = sys.argv[1].upper()
    target = sys.argv[2] if len(sys.argv) > 2 else str(HERE / DEFAULT[which])
    bad = globals()['run_' + which](target)
    print(f'=== {which} {Path(target).name}：{"全部通过" if not bad else str(bad) + " 组不过"} ===')
    sys.exit(1 if bad else 0)

if __name__ == '__main__':
    main()
