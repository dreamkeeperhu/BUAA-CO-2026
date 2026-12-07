# 第 4 步用：mult multu div divu mfhi mflo mthi mtlo。
# 乘法 5 拍、除法 10 拍；忙的时候碰 HI/LO 的指令要停，不碰的照常走。
    ori  $1, $0, 3
    lui  $2, 0xffff
    ori  $2, $2, 0xfffe      # $2 = -2
    mult $2, $1              # -6：HI=ffffffff LO=fffffffa
    mflo $3                  # 紧跟着读：要等乘法做完
    mfhi $4
    multu $2, $1             # HI=00000002 LO=fffffffa
    ori  $5, $0, 5           # 不碰 HI/LO，可以照常走
    ori  $6, $0, 6
    mfhi $7
    mflo $8
    ori  $9, $0, 7
    subu $10, $0, $9         # -7
    div  $10, $1             # -7 / 3：LO=fffffffe(-2) HI=ffffffff(-1)
    mflo $11
    mfhi $12
    divu $9, $1              # 7 / 3：LO=2 HI=1
    mfhi $13
    mflo $14
    mthi $5                  # HI = 5
    mtlo $6                  # LO = 6
    mfhi $15
    mflo $16
    mult $1, $1
    mthi $9                  # 乘法没做完就写 HI：要等乘法做完再写
    mfhi $17                 # 7
    mflo $18                 # 9
    div  $9, $1
    mult $1, $5              # 除法没做完又来乘法：要等
    mflo $19                 # 15
    addu $20, $19, $19       # mflo 的结果马上用
    ori  $21, $0, 100
    mtlo $21
    mflo $22                 # 刚写 LO 就读
    lui  $23, 0x7fff
    ori  $23, $23, 0xffff
    mult $23, $23
    mfhi $24                 # 3fffffff
    mflo $25                 # 00000001
    lw   $26, 0($0)
    mult $26, $1             # lw 后马上乘（普通的寄存器冒险照样有）
    mflo $27
    beq  $27, $0, end
    nop
    ori  $28, $0, 28
end:
    ori  $29, $0, 29
