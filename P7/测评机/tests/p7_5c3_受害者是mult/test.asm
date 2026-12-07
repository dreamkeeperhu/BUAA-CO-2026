# 第 5c 步：受害者就是 mult（它在 E 级已经启动了，规定"无需恢复"）。处理程序不读 HI/LO，
# 回来后 mult 重新执行一次，结果照常。
# 中断: 0x3010
    ori  $1, $0, 0x1001
    mtc0 $1, $12           # 0x3004
    ori  $2, $0, 0x1234    # 0x3008
    ori  $3, $0, 0x10      # 0x300c
    mult $2, $3            # 0x3010  受害者
    mflo $5
    mfhi $6
    divu $2, $3
    mflo $7
    mfhi $8
end:
    beq  $0, $0, end
    nop
.ktext 0x4180
    mfc0 $26, $13
    mfc0 $27, $14
    sb   $0, 0x7f20($0)
    eret
