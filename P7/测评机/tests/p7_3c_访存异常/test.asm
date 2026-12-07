# 第 3c 步：AdEL（Cause = 0x10）和 AdES（Cause = 0x14）。
# 出事的 load 不写寄存器，出事的 store 不写内存、不写 Timer，也不打印。
    ori  $1, $0, 0x7f00      # Timer0
    ori  $2, $0, 1234
    ori  $3, $0, 0x5678
    sw   $3, 0($0)
    ori  $10, $0, 10
    # --- 不对齐 ---
    lw   $10, 1($0)          # AdEL
    lw   $10, 2($0)          # AdEL
    lh   $10, 1($0)          # AdEL
    lh   $11, 2($0)          # 对齐，正常
    lb   $12, 3($0)          # lb 永远对齐
    sw   $3, 2($0)           # AdES
    sh   $3, 3($0)           # AdES
    sh   $3, 2($0)           # 正常
    sb   $3, 1($0)           # 正常
    # --- Timer 只能 lw / sw ---
    sw   $2, 4($1)           # 正常：PRESET = 1234
    lh   $10, 4($1)          # AdEL
    lb   $10, 4($1)          # AdEL
    sh   $3, 4($1)           # AdES
    sb   $3, 4($1)           # AdES
    sw   $3, 8($1)           # 写 COUNT：AdES
    sw   $3, 0x18($1)        # 写 Timer1 COUNT：AdES
    lw   $13, 4($1)          # 1234：PRESET 没被上面那几条改掉
    lw   $14, 8($1)          # 读 COUNT 可以
    # --- 地址不在任何一段里 ---
    ori  $4, $0, 0x3000
    lw   $10, 0($4)          # 0x3000 是 IM：AdEL
    sw   $3, 0($4)           # AdES
    lw   $10, 0x0c($1)       # 0x7f0c：空洞，AdEL
    sw   $3, 0x0c($1)        # AdES
    lw   $10, 0x24($1)       # 0x7f24：AdEL
    sw   $3, 0x24($1)        # AdES
    lw   $10, -4($1)         # 0x7efc：AdEL
    lui  $5, 0x0001
    lw   $10, 0($5)          # 0x10000：AdEL
    lw   $15, 0x2ffc($0)     # DM 最后一个字：正常
    sw   $3, 0x2ffc($0)      # 正常
    lw   $10, 0x3000($0)     # 刚过 DM 末尾：AdEL
    # --- 算地址时加法溢出 ---
    lui  $6, 0x7fff
    ori  $6, $6, 0xfff0
    lw   $10, 0x10($6)       # 0x7ffffff0 + 0x10 溢出：AdEL
    sw   $3, 0x10($6)        # AdES
    lui  $7, 0x8000
    lb   $10, -1($7)         # 0x80000000 - 1 溢出：AdEL
    sb   $3, -1($7)          # AdES
    # --- 出事的 sw 前后都有正常的 sw ---
    sw   $2, 8($0)
    sw   $2, 1($0)           # AdES：这一条不能写
    sw   $3, 12($0)
    lw   $16, 8($0)
    lw   $17, 12($0)
    # --- 出事的 load 后面紧跟着用它 ---
    ori  $18, $0, 18
    lw   $18, 1($0)          # AdEL：$18 保持 18
    addu $19, $18, $18      # 36
    # --- 中断发生器 0x7f20 可以随便写 ---
    sw   $0, 0x20($1)
    sb   $0, 0x21($1)
end:
    beq  $0, $0, end
    nop

.ktext 0x4180
    mfc0 $26, $13
    mfc0 $27, $14
    addi $27, $27, 4
    mtc0 $27, $14
    eret
