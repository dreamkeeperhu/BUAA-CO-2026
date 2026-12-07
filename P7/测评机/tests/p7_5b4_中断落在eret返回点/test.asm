# 第 5b 步：syscall 进处理程序，eret 回到 0x300c；中断在宏观 PC = 0x300c 时到来。
# eret 后面被作废的那条变成气泡，气泡带的是 eret 要回去的地址 0x300c（不是 eret 后面那条的地址），
# 所以在气泡上受理时 EPC = 0x300c，Cause = 0x1000。
# MARS 的中断点模型表达不了"受害者前一条是 eret"，答案是手写的（同名 .expected.txt）：
# 中断: 0x300c
    ori  $1, $0, 0x1001
    mtc0 $1, $12           # 0x3004
    syscall                  # 0x3008
    ori  $7, $0, 7         # 0x300c  受害者
    ori  $8, $0, 8
end:
    beq  $0, $0, end
    nop

.ktext 0x4180
    mfc0 $26, $13
    mfc0 $27, $14
    andi $25, $26, 0x7c
    bne  $25, $0, h_exc
    nop
    sb   $0, 0x7f20($0)      # 响应中断
    eret
    ori  $23, $0, 23         # eret 后面这两条不执行
    sw   $23, 0x100($0)
h_exc:
    addi $27, $27, 4
    mtc0 $27, $14
    eret
