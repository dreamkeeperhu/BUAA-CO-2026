# 第 5d 步：Timer0 模式 1（自动重装，IRQ 只亮一拍）。主程序死等 $20 = 3，等的时候用 mult + mfhi $0
# 制造乘除暂停（M 级大部分时间是气泡），而且不写寄存器（硬件和 MARS 的中断时刻不同，不能有依赖时刻的输出）。
# 一拍的 IRQ 落在气泡上也要受理，否则会漏中断。处理程序只把 $20 加 1。
# 答案: 官方MARS（自制 MARS 收不到模式 1 只亮一拍的 IRQ）
    ori  $1, $0, 0x0401      # IE = 1，IM[0] = 1（Timer0）
    mtc0 $1, $12
    ori  $2, $0, 0x7f00
    ori  $3, $0, 50
    sw   $3, 4($2)           # PRESET = 50
    ori  $21, $0, 3
    ori  $8, $0, 7
    ori  $3, $0, 0xb         # IM = 1，模式 1，开始计数
    sw   $3, 0($2)
loop:
    mult $8, $8
    mfhi $0
    bne  $20, $21, loop
    nop
    sw   $0, 0($2)           # 停 Timer
    ori  $6, $0, 0x666
end:
    beq  $0, $0, end
    nop

.ktext 0x4180
    addi $20, $20, 1
    eret
