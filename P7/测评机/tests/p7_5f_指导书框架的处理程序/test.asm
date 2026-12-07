# 第 5f 步：照指导书"异常处理程序"一节的框架写的处理程序：保存现场（通用寄存器 + HI/LO 存到 0x1000-256 起的栈上）
# → 读 Cause / EPC 判断 → 异常就 EPC + 4、中断就写 0x7f20 → 恢复现场 → eret。指导书原文里的 j 不在 P7 指令集里，换成 beq $0, $0。
# 主程序：寄存器、HI/LO 都有值，先来一次外部中断（受害者是一条 sw），再来两次溢出（处理程序要恢复 HI/LO）。
# 中断: 0x304c
# （MARS 复位后 $gp = 0x1800、$sp = 0x2ffc，硬件是 0，所以开头先给 $28、$29 赋值，处理程序存它们时两边一致）
    ori  $sp, $0, 0x2000
    ori  $28, $0, 0x28
    ori  $1, $0, 0x1401      # IE = 1，IM[2] = 1（外部中断），IM[0] = 1
    mtc0 $1, $12
    lui  $2, 0x1234
    ori  $2, $2, 0x5678
    ori  $3, $0, 0x9abc
    addu $4, $2, $3
    subu $5, $2, $3
    ori  $6, $0, 6
    ori  $7, $0, 7
    ori  $8, $0, 8
    mult $2, $3              # HI/LO 有值，处理程序要保存、恢复
    ori  $9, $0, 9
    ori  $10, $0, 10
    ori  $11, $0, 11
    mflo $12                 # 0x3040
    mfhi $13                 # 0x3044
    sw   $12, 0($0)          # 0x3048
    sw   $13, 4($0)          # 0x304c 受害者（sw：中断那一拍不能写内存）
    # 两次溢出：处理程序 EPC + 4 跳过
    lui  $14, 0x7fff
    ori  $14, $14, 0xffff
    add  $15, $14, $14
    addi $16, $14, 1
    addu $17, $14, $6
    mthi $6
    mtlo $7
    sub  $18, $0, $14
    mfhi $19
    mflo $20
    sw   $19, 8($0)
    sw   $20, 12($0)
end:
    beq  $0, $0, end
    nop

.ktext 0x4180
_entry:
    beq  $0, $0, _save_context
    nop

_main_handler:
    mfc0 $k0, $13
    ori  $k1, $0, 0x7c
    and  $k0, $k0, $k1
    beq  $k0, $0, _interrupt
    nop
    mfc0 $k0, $14            # 异常：跳过出事的指令
    addi $k0, $k0, 4
    mtc0 $k0, $14
    beq  $0, $0, _restore_context
    nop
_interrupt:
    sb   $0, 0x7f20($0)      # 响应中断
    beq  $0, $0, _restore_context
    nop

_exception_return:
    eret
    ori  $30, $0, 0x30       # eret 后面这条不执行

_save_context:
    ori  $k0, $0, 0x1000
    addi $k0, $k0, -256
    sw   $sp, 116($k0)
    addu $sp, $k0, $0
    sw   $1, 4($sp)
    sw   $2, 8($sp)
    sw   $3, 12($sp)
    sw   $4, 16($sp)
    sw   $5, 20($sp)
    sw   $6, 24($sp)
    sw   $7, 28($sp)
    sw   $8, 32($sp)
    sw   $9, 36($sp)
    sw   $10, 40($sp)
    sw   $11, 44($sp)
    sw   $12, 48($sp)
    sw   $13, 52($sp)
    sw   $14, 56($sp)
    sw   $15, 60($sp)
    sw   $16, 64($sp)
    sw   $17, 68($sp)
    sw   $18, 72($sp)
    sw   $19, 76($sp)
    sw   $20, 80($sp)
    sw   $21, 84($sp)
    sw   $22, 88($sp)
    sw   $23, 92($sp)
    sw   $24, 96($sp)
    sw   $25, 100($sp)
    sw   $28, 112($sp)
    sw   $30, 120($sp)
    sw   $31, 124($sp)
    mfhi $k0
    mflo $k1
    sw   $k0, 128($sp)
    sw   $k1, 132($sp)
    beq  $0, $0, _main_handler
    nop

_restore_context:
    lw   $1, 4($sp)
    lw   $2, 8($sp)
    lw   $3, 12($sp)
    lw   $4, 16($sp)
    lw   $5, 20($sp)
    lw   $6, 24($sp)
    lw   $7, 28($sp)
    lw   $8, 32($sp)
    lw   $9, 36($sp)
    lw   $10, 40($sp)
    lw   $11, 44($sp)
    lw   $12, 48($sp)
    lw   $13, 52($sp)
    lw   $14, 56($sp)
    lw   $15, 60($sp)
    lw   $16, 64($sp)
    lw   $17, 68($sp)
    lw   $18, 72($sp)
    lw   $19, 76($sp)
    lw   $20, 80($sp)
    lw   $21, 84($sp)
    lw   $22, 88($sp)
    lw   $23, 92($sp)
    lw   $24, 96($sp)
    lw   $25, 100($sp)
    lw   $28, 112($sp)
    lw   $30, 120($sp)
    lw   $31, 124($sp)
    lw   $k0, 128($sp)
    lw   $k1, 132($sp)
    mthi $k0
    mtlo $k1
    lw   $sp, 116($sp)
    beq  $0, $0, _exception_return
    nop
