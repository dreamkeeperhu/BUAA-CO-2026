# 两列并排对比：左边正确答案，右边 CPU 输出。由 p7judge.py run 调用。
import difflib, re, sys, unicodedata

W = 36
RED, YEL, MAG, GRY, CYN, GRN, END = '\033[31m', '\033[33m', '\033[35m', '\033[90m', '\033[36m', '\033[32m', '\033[0m'

def order_same_time(lines):
    # 官方 tb 用两个 always 分别打印写寄存器（W 级）和写内存（M 级）；同一时刻两行都有时，
    # iverilog 会先打 * 行。W 级那条指令更老，所以同一时刻一律 $ 行在前。
    key = []
    for l in lines:
        m = re.match(r'\s*(\d+)\s*@', l)
        if not m: return lines                       # 没有时间（MARS 答案）就不动
        key.append((int(m.group(1)), '*' in l))
    if len({t for t, _ in key}) <= 1: return lines   # 时间全一样（CPU 里自己打印、没有 timescale）就不可信
    return [l for _, l in sorted(zip(key, lines), key=lambda p: p[0])]

def read(path):
    with open(path) as f:
        lines = order_same_time([l for l in f if l.strip()])
    return [re.sub(r'^\s*\d*\s*(?=@)', '', l).strip() for l in lines]

def pad(s, w):
    n = sum(2 if unicodedata.east_asian_width(c) in 'WF' else 1 for c in s)
    return s + ' ' * max(0, w - n)

def row(no, a, mark, b, color):
    print(f'{color}{no:5}  {pad(a, W)}  {mark}  {b}{END}')

a, b = read(sys.argv[1]), read(sys.argv[2])
rows = []
for tag, i1, i2, j1, j2 in difflib.SequenceMatcher(None, a, b, autojunk=False).get_opcodes():
    if tag == 'equal':
        rows += [('=', x, y) for x, y in zip(a[i1:i2], b[j1:j2])]
        continue
    dels, adds = a[i1:i2], b[j1:j2]
    for t in range(max(len(dels), len(adds))):
        if t < len(dels) and t < len(adds): rows.append(('!', dels[t], adds[t]))
        elif t < len(dels): rows.append(('-', dels[t], ''))
        else: rows.append(('+', '', adds[t]))

print(f'\n{CYN}{"#":>5}  {pad("正确答案 expected.txt", W)}     你的 CPU out.txt{END}')
print(GRY + '  ' + '-' * (W * 2 + 12) + END)
bad, first = 0, None
for no, (tag, x, y) in enumerate(rows, 1):
    if tag == '=': row(no, x, ' ', y, GRY)
    elif tag == '!': row(no, x, '≠', y, RED)
    elif tag == '-': row(no, x, '<', '(你少写了这一行)', YEL)
    else: row(no, '(答案里没有这一行)', '>', y, MAG)
    if tag != '=':
        bad += 1; first = first or no
print(GRY + '  ' + '-' * (W * 2 + 12) + END)
if bad == 0: print(f'{GRN}  全部一致 ({len(a)} 行){END}')
else:
    print(f'{RED}  有 {bad} 行不同，第一处在第 {first} 行。{END}')
    print(f'{GRY}  ≠ 值不同    < 你少写了    > 你多写了{END}')
