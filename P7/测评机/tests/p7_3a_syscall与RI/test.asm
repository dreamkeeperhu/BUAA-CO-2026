# 第 3a 步：syscall 和 RI。处理程序把 Cause 读进 $26、EPC 读进 $27，EPC+4 后返回。
# syscall 的 Cause = 0x20（ExcCode 8），RI 的 Cause = 0x28（ExcCode 10）。
    ori  $1, $0, 1
    ori  $2, $0, 2
    addu $3, $1, $2           # 比 syscall 老：照常写
    syscall
    mthi $2                   # syscall 在 M 时它在 E：不能改 HI（处理程序读 HI 看得出来）
    mfhi $4                   # 回来以后 mthi 正常执行：2
    # 连续两个 syscall
    syscall
    syscall
    ori  $5, $0, 5
    # 认不出的指令
    ri                        # 0xfc000000：opcode 111111
    ori  $6, $0, 6
    rir                       # 0x0000003f：R 型，funct 111111
    ori  $7, $0, 7
    rix                       # 0x7c000000：opcode 011111
    ori  $8, $0, 8
    # 出事的前一条是 lw、后一条是 sw
    sw   $3, 0($0)
    lw   $9, 0($0)
    syscall
    sw   $9, 4($0)
    lw   $10, 4($0)
    # 异常指令紧跟在一条 load-use 暂停后面
    lw   $11, 0($0)
    addu $12, $11, $11
    ri
    ori  $13, $0, 13
end:
    beq  $0, $0, end
    nop

.ktext 0x4180
    mfc0 $26, $13
    mfc0 $27, $14
    mfhi $25
    addi $27, $27, 4
    mtc0 $27, $14
    eret
