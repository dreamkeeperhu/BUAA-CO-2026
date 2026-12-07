# 第 3 步用：lb lh sb sh。四个字节位置、两个半字位置、正负号、冒险都有。
    lui  $1, 0x80ff
    ori  $1, $1, 0x7f01      # $1 = 0x80ff7f01
    sw   $1, 0($0)           # 内存 0: 01 7f ff 80（小端，低地址在低位）
    lb   $2, 0($0)           # 01       → 00000001
    lb   $3, 1($0)           # 7f       → 0000007f
    lb   $4, 2($0)           # ff       → ffffffff
    lb   $5, 3($0)           # 80       → ffffff80
    lh   $6, 0($0)           # 7f01     → 00007f01
    lh   $7, 2($0)           # 80ff     → ffff80ff
    lui  $8, 0x1234
    ori  $8, $8, 0x5678
    sw   $8, 4($0)
    ori  $9, $0, 0xab
    sb   $9, 4($0)           # 12 34 56 ab
    sb   $9, 5($0)           # 12 34 ab ab
    sb   $9, 6($0)           # 12 ab ab ab
    sb   $9, 7($0)           # ab ab ab ab
    ori  $10, $0, 0xcdef
    sh   $10, 4($0)          # ab ab cd ef
    sh   $10, 6($0)          # cd ef cd ef
    sw   $0, 8($0)
    lui  $11, 0xffff
    ori  $11, $11, 0xff00    # 低字节是 00：抓"只 OR 不清位"
    ori  $12, $0, 0xffff
    sw   $12, 8($0)          # 0000ffff
    sb   $11, 9($0)          # 0000 00 ff
    lb   $13, 8($0)          # ff → ffffffff
    addu $14, $13, $13       # lb 后马上用：必须是扩展后的值
    lh   $15, 8($0)          # 00ff → 000000ff
    sb   $15, 11($0)         # lh 后马上 sb（W→M 转发，再移到第 3 字节）
    lw   $16, 8($0)
    ori  $17, $0, 12
    sb   $16, 1($17)         # 基址刚算出来
    sh   $16, 2($17)
    lb   $18, 3($17)
    lh   $19, 2($17)
    beq  $18, $19, eq        # lb/lh 后马上比较
    nop
    ori  $20, $0, 20
eq:
    lw   $21, 12($0)
