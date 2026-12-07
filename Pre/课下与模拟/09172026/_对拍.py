#!/usr/bin/env python3
# Pre 模拟卷 09172026 · 参考模型与对拍。做题时不要打开。
#   python3 _对拍.py T1 [tetris.circ]
#   python3 _对拍.py T2 [merge.v]
#   python3 _对拍.py T3 [spiral.asm]
import os, random, re, subprocess, sys
from pathlib import Path

HERE    = Path(__file__).resolve().parent
MARS    = os.environ.get('CO_MARS_JAR', '/Applications/Mars.jar')
LOGISIM = os.environ.get('CO_LOGISIM_271', '/Applications/Logisim.app/Contents/Resources/logisim.jar')
BUILD   = HERE / '_build'

# ---------------------------------------------------------------- 参考模型
def ref_T1(steps):
    """steps: [(rst,en,pos,len)] -> [(row,res)]，每项是该上升沿之后的值"""
    row, out = 0, []
    for rst, en, pos, ln in steps:
        if rst:                       row, res = 0, 0
        elif not en:                  res = 0
        elif pos + ln > 7:            res = 3
        else:
            mask = (3 if ln else 1) << pos
            if row & mask:            res = 0
            else:
                row |= mask
                if row == 0xFF:       row, res = 0, 2
                else:                 res = 1
        out.append((row, res))
    return out

def ref_T2(v):
    a = [x for x in ((v >> (4*i)) & 15 for i in range(8)) if x]
    b, score, i = [], 0, 0
    while i < len(a):
        if i+1 < len(a) and a[i] == a[i+1] and a[i] != 15:
            b.append(a[i]+1); score += a[i]+1; i += 2
        else:
            b.append(a[i]); i += 1
    return sum(x << (4*i) for i, x in enumerate(b)), score

def ref_T3(n, m, g):
    if not (1 <= n <= 10 and 1 <= m <= 10): return 'Invalid'
    top, bot, lf, rt, seq = 0, n-1, 0, m-1, []
    while top <= bot and lf <= rt:
        for j in range(lf, rt+1): seq.append(g[top][j])
        top += 1
        for i in range(top, bot+1): seq.append(g[i][rt])
        rt -= 1
        if top <= bot:
            for j in range(rt, lf-1, -1): seq.append(g[bot][j])
            bot -= 1
        if lf <= rt:
            for i in range(bot, top-1, -1): seq.append(g[i][lf])
            lf += 1
    d = max((abs(seq[i+1]-seq[i]) for i in range(len(seq)-1)), default=0)
    return '\n'.join(map(str, seq + [d]))

# ---------------------------------------------------------------- 测试数据
def cases_T1():
    yield [(1,0,0,0),(0,1,0,1),(0,1,1,0),(0,1,7,1),(0,0,2,0),
           (0,1,2,1),(0,1,6,1),(0,1,4,0),(0,1,4,0),(0,1,5,0)]
    yield [(1,0,0,0)] + [(0,1,p,0) for p in range(8)] + [(0,1,0,0)]        # 逐格填满并消行
    yield [(1,0,0,0)] + [(0,1,p,1) for p in (0,2,4,6)] + [(0,1,0,1)]       # 四个宽 2 填满
    yield [(1,0,0,0)] + [(0,1,7,1)]*3 + [(0,1,7,0),(0,1,6,1)]              # 越界后仍可继续
    yield [(1,0,0,0),(0,1,3,1),(1,0,0,0),(0,1,3,1)]                        # 中途复位
    yield [(1,0,0,0),(0,1,0,1),(0,0,0,1),(0,0,7,1),(0,1,2,0)]              # en=0 不改变
    for _ in range(12):
        steps = [(1,0,0,0)]
        for _ in range(random.randint(10, 40)):
            steps.append((random.random()<.06, random.random()<.9,
                          random.randrange(8), random.randrange(2)))
        yield [(int(a),int(b),c,d) for a,b,c,d in steps]

def cases_T2():
    for v in (0x00003321, 0x00002222, 0x00000303, 0xFF0F0005, 0x00000000,
              0x11111111, 0xFFFFFFFF, 0x0000000F, 0xF0F0F0F0, 0x12344321,
              0x00110011, 0x10101010, 0xEEEEEEEE, 0x87654321):
        yield v
    for _ in range(300):
        yield random.getrandbits(32)
    for _ in range(300):                     # 稀疏 + 小值域，逼出合并链
        yield sum(random.choice([0,0,1,1,2,2,3,15]) << (4*i) for i in range(8))

def cases_T3():
    yield 3, 3, [[1,2,3],[4,5,6],[7,8,9]]
    yield 3, 2, [[-5,10],[3,-10000],[7,7]]
    yield 1, 1, [[7]]
    yield 0, 5, []
    yield 5, 0, []
    yield 11, 3, []
    yield 3, 11, []
    yield -1, -1, []
    yield 1, 10, [list(range(10))]
    yield 10, 1, [[i] for i in range(10)]
    yield 10, 10, [[i*10+j for j in range(10)] for i in range(10)]
    yield 2, 4, [[1,2,3,4],[5,6,7,8]]
    yield 4, 2, [[1,2],[3,4],[5,6],[7,8]]
    for _ in range(30):
        n, m = random.randint(1,10), random.randint(1,10)
        yield n, m, [[random.randint(-10000,10000) for _ in range(m)] for _ in range(n)]

# ---------------------------------------------------------------- 运行器
def sim_prepare():
    BUILD.mkdir(exist_ok=True)
    src = HERE.parent / 'logisim' / '_tools' / 'Sim.java'
    if not (BUILD/'Sim.class').exists() or (BUILD/'Sim.class').stat().st_mtime < src.stat().st_mtime:
        subprocess.run(['javac','-nowarn','-cp',LOGISIM,'-d',str(BUILD),str(src)], check=True)

def run_T1(circ, name=None):
    sim_prepare()
    name = name or ('main' if 'tetris' not in Path(circ).stem else 'tetris')
    bad = 0
    for i, steps in enumerate(cases_T1(), 1):
        script = ['SET clk 0']
        for rst, en, pos, ln in steps:
            script += [f'SET rst {rst}', f'SET en {en}', f'SET pos {pos}', f'SET len {ln}',
                       'SET clk 1', 'SHOW', 'SET clk 0']
        p = subprocess.run(['java','-Djava.awt.headless=true','-cp',f'{BUILD}:{LOGISIM}',
                            'Sim', circ, name], input='\n'.join(script)+'\n',
                           capture_output=True, text=True, timeout=120)
        rows = [l for l in p.stdout.splitlines() if '=' in l]
        if len(rows) != len(steps):
            print(f'#{i} ✗ 仿真输出行数不对（{len(rows)}/{len(steps)}）\n{p.stdout[:400]}{p.stderr[:400]}')
            return 1
        exp = ref_T1(steps)
        for k, (line, (erow, eres)) in enumerate(zip(rows, exp), 1):
            d = dict(kv.split('=') for kv in re.split(r'\s{2,}', line.strip()) if '=' in kv)
            got = (d.get('row','').replace(' ',''), d.get('res','').replace(' ',''))
            if got != (format(erow,'08b'), format(eres,'02b')):
                rst, en, pos, ln = steps[k-1]
                print(f'#{i} 第 {k} 个时钟沿 ✗  rst={rst} en={en} pos={pos} len={ln}')
                print(f'    期望 row={format(erow,"08b")} res={format(eres,"02b")}  实得 row={got[0]} res={got[1]}')
                bad += 1
                break
        if bad >= 5: print('...先修这几组'); break
    return bad

TB = r'''`timescale 1ns/1ps
module tb;
  reg [31:0] mem [0:%d];
  reg [31:0] in; wire [31:0] out; wire [7:0] score; integer i;
  merge u(.in(in), .out(out), .score(score));
  initial begin
    $readmemh("vec.hex", mem);
    for (i = 0; i <= %d; i = i + 1) begin
      in = mem[i]; #1;
      $display("%%h %%h %%d", in, out, score);
    end
    $finish;
  end
endmodule
'''

def run_T2(src):
    vecs = list(cases_T2())
    work = BUILD / 't2'; work.mkdir(parents=True, exist_ok=True)
    (work/'vec.hex').write_text('\n'.join(format(v,'08x') for v in vecs)+'\n')
    (work/'tb.v').write_text(TB % (len(vecs)-1, len(vecs)-1))
    c = subprocess.run(['iverilog','-o','a.out','tb.v',str(Path(src).resolve())],
                       cwd=work, capture_output=True, text=True)
    if c.returncode:
        print('编译失败：\n' + c.stdout + c.stderr); return 1
    r = subprocess.run(['vvp','a.out'], cwd=work, capture_output=True, text=True, timeout=120)
    lines = [l for l in r.stdout.splitlines() if re.match(r'^[0-9a-fxzA-F]{8} ', l)]
    if len(lines) != len(vecs):
        print(f'仿真输出行数不对（{len(lines)}/{len(vecs)}）\n{r.stdout[:400]}'); return 1
    bad = 0
    for v, line in zip(vecs, lines):
        _, out, score = line.split()
        eo, es = ref_T2(v)
        if out.lower() != format(eo,'08x') or score.strip() != str(es):
            print(f'✗ in=32\'h{v:08X}  期望 out=32\'h{eo:08X} score={es}  实得 out={out} score={score.strip()}')
            bad += 1
            if bad >= 8: print('...先修这几组'); break
    return bad

def run_T3(asm):
    bad = 0
    for i, (n, m, g) in enumerate(cases_T3(), 1):
        nums = [n, m] + ([x for row in g for x in row] if 1 <= n <= 10 and 1 <= m <= 10 else [])
        exp = ref_T3(n, m, g)
        try:
            p = subprocess.run(['java','-jar',MARS,'nc','sm',asm],
                               input='\n'.join(map(str,nums))+'\n',
                               capture_output=True, text=True, timeout=60)
        except subprocess.TimeoutExpired:
            print(f'#{i} 超时  n={n} m={m}'); bad += 1; continue
        got = (p.stdout + p.stderr).strip()
        if got != exp:
            print(f'#{i} ✗  n={n} m={m}')
            print('    期望 ' + exp.replace('\n',' '))
            print('    实得 ' + got.replace('\n',' ')[:200])
            bad += 1
            if bad >= 5: print('...先修这几组'); break
    return bad

DEFAULT = {'T1':'tetris.circ', 'T2':'merge.v', 'T3':'spiral.asm'}

def main():
    which = sys.argv[1].upper()
    target = sys.argv[2] if len(sys.argv) > 2 else str(HERE / DEFAULT[which])
    extra = sys.argv[3:4]
    bad = run_T1(target, *extra) if which=='T1' else {'T2':run_T2,'T3':run_T3}[which](target)
    print(f'=== {which} {Path(target).name}：{"全部通过" if not bad else str(bad)+" 组不过"} ===')

if __name__ == '__main__':
    main()
