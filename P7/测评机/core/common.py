# 公共小工具：输出规范化、冒险覆盖统计、终端颜色。
import os, re

GRN, RED, YEL, GRY, CYN, END = '\033[32m', '\033[31m', '\033[33m', '\033[90m', '\033[36m', '\033[0m'
if os.name == 'nt':
    os.system('')                      # 让 Windows 终端认 ANSI 颜色


def order_same_time(lines):
    # 官方 tb 用两个 always 分别打印写寄存器（W 级）和写内存（M 级）；同一时刻两行都有时，
    # 谁先打印因仿真器而异。W 级那条指令更老，所以同一时刻一律 $ 行在前。
    key = []
    for l in lines:
        m = re.match(r'\s*(\d+)\s*@', l)
        if not m: return lines                       # 没有时间（MARS 答案）就不动
        key.append((int(m.group(1)), '*' in l))
    if len({t for t, _ in key}) <= 1: return lines   # 时间全一样（CPU 里自己打印、没有 timescale）就不可信
    return [l for _, l in sorted(zip(key, lines), key=lambda p: p[0])]


def norm(lines):
    """去掉时间、去掉写 $0 的行（MARS 会记，tb 不打印），只留 @ 开头的写入记录"""
    out = []
    for l in order_same_time([l for l in lines if '@' in l]):
        l = re.sub(r'^\s*\d*\s*(?=@)', '', l).strip()
        if re.search(r'\$\s*0 <=', l): continue
        out.append(l)
    return out


def first_diff(a, b):
    return next((i for i in range(min(len(a), len(b))) if a[i] != b[i]), min(len(a), len(b)))


# ---------------- 冒险覆盖：谁写 × 谁读 × 隔几条 ----------------
# 写：R 型运算 / I 型运算 / lui / 读内存 / jal / mfhi mflo / mfc0
# 读：R 型 rs rt、I 型 rs、访存基址、存数 rt、分支 rs rt、jr、乘除 rs rt、mthi/mtlo、mtc0 的 rt
PRODS = ['R', 'I', 'lui', 'ld', 'jal', 'mf', 'c0']
SLOTS = ['R.rs', 'R.rt', 'I.rs', 'ld.base', 'st.base', 'st.rt', 'br.rs', 'br.rt', 'jr.rs',
         'md.rs', 'md.rt', 'mt.rs', 'c0.rt']


def coverage(trace, cov, zero):
    last = {}                               # 寄存器 → 最近一次写它的指令下标和类别
    for j, (cls, dst, srcs) in enumerate(trace):
        for slot, r in srcs:
            if r in last and j - last[r][0] <= 3:
                if r == 0: zero[slot] += 1
                else:      cov[(last[r][1], slot, j - last[r][0])] += 1
        if cls in PRODS:
            last[dst] = (j, cls)


def impossible(p, s, d):
    # jal 后面第 1 条是延迟槽，不能放跳转；lui 写不出代码地址，不能给 jr 用
    return (p == 'jal' and d == 1 and s in ('br.rs', 'br.rt', 'jr.rs')) or (p == 'lui' and s == 'jr.rs')
