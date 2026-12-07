# 鞍点
.data
a:       .space 400
invalid: .asciiz "Invalid"
x:       .space 400
y:       .space 400

.text
main:
    # 读 n
    li $v0, 5
    syscall
    move $s0, $v0

    # 读 m
    li $v0, 5
    syscall
    move $s1, $v0

    # 合法性检查
    bgt $s0, 10, invalidEnd
    blt $s0, 1, invalidEnd
    bgt $s1, 10, invalidEnd
    blt $s1, 1, invalidEnd

    la $s2, a
    li $s3, 0              # 鞍点数量

    # =========================
    # 输入矩阵
    # =========================
    li $t0, 0

loopInputI:
    bge $t0, $s0, endInputI

    li $t1, 0

loopInputJ:
    bge $t1, $s1, endInputJ

    mul $t6, $t0, $s1
    addu $t6, $t6, $t1
    mul $t6, $t6, 4
    addu $t6, $t6, $s2

    li $v0, 5
    syscall
    sw $v0, 0($t6)

    addu $t1, $t1, 1
    j loopInputJ

endInputJ:
    addu $t0, $t0, 1
    j loopInputI


    # =========================
    # 寻找鞍点
    # =========================
endInputI:
    li $t0, 0              # i

loopI:
    bge $t0, $s0, endI

    li $t1, 0              # j

loopJ:
    bge $t1, $s1, endJ

    # t7 = a[i][j]
    mul $t6, $t0, $s1
    addu $t6, $t6, $t1
    mul $t6, $t6, 4
    addu $t6, $t6, $s2
    lw $t7, 0($t6)

    # =========================
    # 检查是否为本行最小
    # =========================
    li $t2, 0

loopK1:
    bge $t2, $s1, endK1

    mul $t6, $t0, $s1
    addu $t6, $t6, $t2
    mul $t6, $t6, 4
    addu $t6, $t6, $s2

    lw $t8, 0($t6)

    # candidate > 某元素，则不是行最小
    bgt $t7, $t8, notSaddle

    addu $t2, $t2, 1
    j loopK1


    # =========================
    # 检查是否为本列最大
    # =========================
endK1:
    li $t2, 0

loopK2:
    bge $t2, $s0, endK2

    mul $t6, $t2, $s1
    addu $t6, $t6, $t1
    mul $t6, $t6, 4
    addu $t6, $t6, $s2

    lw $t8, 0($t6)

    # candidate < 某元素，则不是列最大
    blt $t7, $t8, notSaddle

    addu $t2, $t2, 1
    j loopK2


    # =========================
    # 是鞍点，保存 i、j
    # =========================
endK2:
    mul $t6, $s3, 4

    la $t8, x
    addu $t8, $t8, $t6
    sw $t0, 0($t8)

    la $t8, y
    addu $t8, $t8, $t6
    sw $t1, 0($t8)

    addu $s3, $s3, 1


notSaddle:
    addu $t1, $t1, 1
    j loopJ

endJ:
    addu $t0, $t0, 1
    j loopI


    # =========================
    # 输出
    # =========================
endI:
    # 第一行：鞍点数量
    move $a0, $s3
    li $v0, 1
    syscall

    li $a0, 10
    li $v0, 11
    syscall

    li $t0, 0              # 第几个鞍点

loopOutput:
    bge $t0, $s3, exit

    mul $t6, $t0, 4

    # 读 x[k]
    la $t7, x
    addu $t7, $t7, $t6
    lw $t1, 0($t7)         # 行，0-based

    # 读 y[k]
    la $t7, y
    addu $t7, $t7, $t6
    lw $t2, 0($t7)         # 列，0-based

    # 输出行号 i+1
    addu $a0, $t1, 1
    li $v0, 1
    syscall

    # 空格
    li $a0, 32
    li $v0, 11
    syscall

    # 输出列号 j+1
    addu $a0, $t2, 1
    li $v0, 1
    syscall

    # 空格
    li $a0, 32
    li $v0, 11
    syscall

    # 重新算 a[i][j] 地址
    mul $t6, $t1, $s1
    addu $t6, $t6, $t2
    mul $t6, $t6, 4
    addu $t6, $t6, $s2

    lw $a0, 0($t6)
    li $v0, 1
    syscall

    # 换行
    li $a0, 10
    li $v0, 11
    syscall

    addu $t0, $t0, 1
    j loopOutput


# =========================
# 非法输入
# =========================
invalidEnd:
    la $a0, invalid
    li $v0, 4
    syscall

    li $a0, 10
    li $v0, 11
    syscall

    li $v0, 10
    syscall


# =========================
# 正常结束
# =========================
exit:
    li $v0, 10
    syscall