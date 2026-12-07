# 第 4 步：受害者是处理程序里的指令：EXL = 1，不受理；eret 回去 EXL 清 0 后才进来。
# 先用 syscall 进处理程序，中断在处理程序的 addi（0x41a0）上到来。
# 注意：这种"晚一点才受理"的情况，MARS 会比流水线晚一条指令受理，这没有统一标准。
# 所以受理点前后都是 nop，处理程序也不打印 EPC，只要求输出的顺序对。
# 中断: 0x41a0
    ori  $1, $0, 0x1001       # SR：IM[12]（外部中断那根线）+ IE
    mtc0 $1, $12
    ori  $2, $0, 2
    syscall
    nop
    nop
    nop
    ori  $3, $0, 3
    ori  $4, $0, 4
end:
    beq  $0, $0, end
    nop


.ktext 0x4180
    mfc0 $26, $13
    andi $25, $26, 0x7c
    bne  $25, $0, exc
    nop
    ori  $25, $0, 0x7f20      # 中断：不读 EPC（受理点 MARS 和流水线可能差一条 nop，见开头说明）
    sw   $0, 0($25)
    eret
exc:
    mfc0 $27, $14
    addi $27, $27, 4
    mtc0 $27, $14
    eret
