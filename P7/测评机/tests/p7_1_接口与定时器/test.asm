# 第 1 步：新接口 + 系统桥 + 两个 Timer。
# 只读写 Timer 的 CTRL、PRESET，不打开计数（CTRL[0]=0），所以 COUNT 一直是 0。
# 写 Timer、写 0x7f20 都不打印；读 Timer 读到的值会随写寄存器打印出来。
    ori  $1, $0, 0x7f00
    ori  $2, $0, 0x7f10
    ori  $3, $0, 1234
    sw   $3, 4($1)            # Timer0 PRESET = 1234
    lw   $4, 4($1)
    addu $5, $4, $4           # 读 Timer 紧跟着用：和读 DM 一样要停一拍
    lui  $6, 0xffff
    ori  $6, $6, 0xfff6
    sw   $6, 0($1)            # Timer0 CTRL 只留低 4 位：0110
    lw   $7, 0($1)
    lw   $8, 8($1)            # COUNT = 0
    ori  $9, $0, 0x000e
    sw   $9, 0($2)            # Timer1 CTRL = 1110
    lui  $10, 0x1357
    sw   $10, 4($2)           # Timer1 PRESET
    lw   $11, 0($2)
    lw   $12, 4($2)
    lw   $13, 4($1)           # Timer0 没被 Timer1 的写影响
    sw   $12, 0($0)           # DM 照常写、照常打印
    lw   $14, 0($0)
    sb   $3, 5($0)
    lh   $15, 4($0)
    sw   $0, 0x20($1)         # 写中断发生器 0x7f20：不打印
    ori  $16, $0, 0x2ffc
    sw   $11, 0($16)          # DM 最后一个字
    lw   $17, 0($16)
    sw   $17, 4($1)           # 从 DM 读出来马上写进 Timer
    lw   $18, 4($1)
    beq  $18, $17, ok
    nop
    ori  $19, $0, 19
ok:
    ori  $20, $0, 20
