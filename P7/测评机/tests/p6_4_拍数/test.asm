# 乘除单元忙时的暂停（start 1 拍 + 乘 5 拍 / 除 10 拍），值照常和答案比。
# 每组前面放一条 ori 当"起点"，看后面的写回比起点晚了几拍。
# 故意不用 lw，也不制造 rs/rt 冲突，这样出现的停顿只可能来自 MDU。

# A. mult 紧跟 mflo：start 1 拍 + busy 5 拍，mflo 要停 6 拍
    ori   $1, $0, 3
    ori   $2, $0, 5
    mult  $1, $2
    mflo  $3

# B. 中间隔 2 条不碰 HI/LO 的：这 2 条照常走，mflo 少停 2 拍
    ori   $4, $0, 1
    mult  $1, $2
    ori   $5, $0, 2
    ori   $6, $0, 3
    mflo  $7

# C. 隔 5 条：只剩最后 1 拍要停
    ori   $4, $0, 4
    mult  $1, $2
    ori   $5, $0, 5
    ori   $5, $0, 6
    ori   $5, $0, 7
    ori   $5, $0, 8
    ori   $5, $0, 9
    mfhi  $8

# D. 隔 6 条：刚好不用停
    ori   $4, $0, 10
    mult  $1, $2
    ori   $5, $0, 11
    ori   $5, $0, 12
    ori   $5, $0, 13
    ori   $5, $0, 14
    ori   $5, $0, 15
    ori   $5, $0, 16
    mflo  $9

# E. 除法：start 1 拍 + busy 10 拍，mfhi 停 11 拍
    ori   $4, $0, 17
    div   $2, $1
    mfhi  $10

# F. 乘法紧跟乘法：第二个 multu 要等第一个做完，mflo 再等第二个
    ori   $4, $0, 18
    multu $1, $2
    multu $2, $2
    mflo  $11

# G. 乘法没做完就 mthi：mthi 要等；mthi 不会让 MDU 忙，mfhi 紧跟也不用停
    ori   $4, $0, 19
    mult  $1, $1
    mthi  $2
    mfhi  $12

# H. 只有 mtlo 和 mflo：MDU 没忙过，谁都不用停
    ori   $4, $0, 20
    mtlo  $1
    mflo  $13

# I. 除法后面隔一条再来乘法：乘法等除法，mflo 再等乘法
    ori   $4, $0, 21
    divu  $2, $1
    ori   $5, $0, 22
    mult  $2, $2
    mflo  $14

# J. mflo 的结果马上被用：走转发，不停
    ori   $4, $0, 23
    mflo  $15
    addu  $16, $15, $15
    ori   $17, $0, 24
