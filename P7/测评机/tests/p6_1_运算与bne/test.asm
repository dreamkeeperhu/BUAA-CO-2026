# 第 2 步用：and or slt sltu addi andi bne（外加 add sub，P6 里仍不查溢出）
    lui  $1, 0xffff
    ori  $1, $1, 0xfff0      # $1 = -16
    ori  $2, $0, 0x00ff      # $2 = 255
    and  $3, $1, $2          # 0xf0
    or   $4, $1, $2          # 0xffffffff
    slt  $5, $1, $2          # -16 < 255      → 1
    sltu $6, $1, $2          # 0xfffffff0 < 255 → 0
    slt  $7, $2, $1          # 0
    sltu $8, $2, $1          # 1
    addi $9, $0, -1          # 立即数符号扩展：0xffffffff
    addi $10, $9, 0x7fff     # 0x7ffe
    andi $11, $1, 0xff0f     # 立即数零扩展：0xff00
    andi $12, $9, 0x8000     # 0x8000（不是 0xffff8000）
    add  $13, $3, $4
    sub  $14, $3, $4
    slt  $15, $14, $13       # 冒险：刚算完就比
    and  $16, $15, $15
    bne  $5, $6, b1          # 1 ≠ 0，跳
    ori  $17, $0, 17         # 延迟槽
    ori  $18, $0, 18         # 被跳过
b1:
    bne  $5, $8, b2          # 1 = 1，不跳
    ori  $19, $0, 19
    ori  $20, $0, 20
b2:
    addi $21, $0, 5
    bne  $21, $0, b3         # 刚写完就在 D 级比较（要暂停）
    nop
    ori  $22, $0, 22
b3:
    sw   $21, 0($0)
    lw   $23, 0($0)
    bne  $23, $21, b4        # lw 后马上比较：相等，不跳
    nop
    ori  $24, $0, 24
b4:
    slt  $25, $0, $9         # 0 < -1 → 0
    sltu $26, $0, $9         # 0 < 0xffffffff → 1
    or   $27, $25, $26
    andi $28, $27, 1
