# 第 4 步：中断来的时候 IE = 0，不受理；interrupt 一直挂着（Cause.IP 看得到），打开 IE 以后才进处理程序。
# 中断: 0x300c
# 注意：这种"晚一点才受理"的情况，MARS 会比流水线晚一条指令受理，这没有统一标准。
# 所以受理点前后都是 nop，处理程序也不打印 EPC，只要求输出的顺序对。
    ori  $1, $0, 0x1000       # 只开 IM[12]，IE = 0
    mtc0 $1, $12
    ori  $2, $0, 2
    ori  $3, $0, 3            # 受害者
    ori  $4, $0, 4
    nop
    nop
    mfc0 $5, $13              # IP[12] = 1：0x1000
    ori  $1, $0, 0x1001
    mtc0 $1, $12              # 打开 IE，马上进处理程序
    nop
    nop
    nop
    ori  $6, $0, 6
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
