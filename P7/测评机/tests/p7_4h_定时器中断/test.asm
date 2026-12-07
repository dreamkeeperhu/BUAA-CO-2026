# 第 4 步：Timer 中断（HWInt[0] = Timer0，HWInt[1] = Timer1）。
# MARS 的 Timer 按指令数走，硬件按时钟走，中断落在哪条指令上两边不一样。
# 所以这里主程序只是死等标志（等的时候不写寄存器），处理程序不打印 Cause / EPC，
# 只要求"几次中断、按什么顺序"一致。
# 两段都用模式 0：数到 0 后 IRQ 一直挂着，处理程序写 CTRL = 0 把它撤掉。
    ori  $24, $0, 0x7f00      # Timer0
    ori  $23, $0, 0x7f10      # Timer1
    ori  $1, $0, 0x0c01       # SR：IM[10]（Timer0）+ IM[11]（Timer1）+ IE
    mtc0 $1, $12
    # --- 1. Timer0 模式 0：数到 0 发一次中断，IRQ 一直挂着，直到处理程序改 CTRL ---
    ori  $1, $0, 10
    sw   $1, 4($24)           # PRESET = 10
    ori  $1, $0, 0x9          # CTRL：IM = 1，模式 0，开始计数
    sw   $1, 0($24)
w1:
    beq  $20, $0, w1
    nop
    ori  $2, $0, 2
    # --- 2. Timer1 模式 0：走的是另一根中断线 HWInt[1] ---
    #     （模式 1 周期中断的 IRQ 只高一拍，MARS 收不到，这里不测）
    ori  $22, $0, 1           # 告诉处理程序：现在是第 2 段
    ori  $1, $0, 20
    sw   $1, 4($23)           # PRESET = 20
    ori  $1, $0, 0x9
    sw   $1, 0($23)
w2:
    beq  $21, $0, w2
    nop
    ori  $3, $0, 3
    # --- 3. Timer0 数到 0 了，但 IM[10] 关着：不受理 ---
    ori  $1, $0, 0x0801       # 只留 IM[11] + IE
    mtc0 $1, $12
    ori  $1, $0, 5
    sw   $1, 4($24)
    ori  $1, $0, 0x9
    sw   $1, 0($24)
    ori  $5, $0, 60
w3:
    addi $5, $5, -1           # 空转 60 圈，够 Timer0 数完了
    bne  $5, $0, w3
    nop
    ori  $4, $0, 4
end:
    beq  $0, $0, end
    nop

.ktext 0x4180
    bne  $22, $0, t1
    nop
    sw   $0, 0($24)           # Timer0：CTRL 清 0，IRQ 撤掉
    ori  $20, $0, 1
    eret
t1:
    sw   $0, 0($23)           # Timer1：CTRL 清 0
    ori  $21, $0, 1
    eret
