# 第 5c 步：受害者在 M 级时 mult 在 E 级，不能启动：处理程序读 HI/LO 是旧值（0x11 / 0x22），
# 而且处理程序里的 mfhi/mflo 不用等乘法。回来后 mult 正常执行。
# 中断: 0x301c
    ori  $1, $0, 0x1001
    mtc0 $1, $12           # 0x3004
    ori  $2, $0, 0x11      # 0x3008
    ori  $3, $0, 0x22      # 0x300c
    mthi $2                 # 0x3010
    mtlo $3                 # 0x3014
    ori  $6, $0, 6         # 0x3018
    ori  $4, $0, 4         # 0x301c  受害者
    mult $2, $3            # 0x3020
    mflo $5
    mfhi $7
end:
    beq  $0, $0, end
    nop
.ktext 0x4180
    mfc0 $26, $13
    mfc0 $27, $14
    mfhi $24
    mflo $25
    sb   $0, 0x7f20($0)
    eret
