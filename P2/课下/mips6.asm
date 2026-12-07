.data
a: .space 1200

.text
main:
    li $v0, 5
    syscall
    move $s0, $v0

    la $s2, a

    li $t6, 1
    sw $t6, 0($s2)

    li $t2, 1       # len
    li $t0, 2       # i
    li $s3, 10000   # BASE

loopI:
    bgt $t0, $s0, endI

    li $t3, 0       # carry = 0
    li $t1, 0       # j = 0

loopJ:
    bge $t1, $t2, endJ

    sll $t6, $t1, 2
    addu $t6, $t6, $s2

    lw $t7, 0($t6)

    mul $t8, $t7, $t0
    addu $t8, $t8, $t3

    div $t8, $s3
    mfhi $t7
    sw $t7, 0($t6)
    mflo $t3

    addiu $t1, $t1, 1
    j loopJ

endJ:
loopCarry:
    blez $t3, endCarry

    sll $t6, $t2, 2
    addu $t6, $t6, $s2

    div $t3, $s3
    mfhi $t7
    sw $t7, 0($t6)
    mflo $t3

    addiu $t2, $t2, 1
    j loopCarry

endCarry:
    addiu $t0, $t0, 1
    j loopI

endI:
    # 最高位直接输出
    addiu $t1, $t2, -1
    sll $t6, $t1, 2
    addu $t6, $t6, $s2
    lw $a0, 0($t6)

    li $v0, 1
    syscall

    addiu $t1, $t1, -1

printLoop:
    bltz $t1, Exit

    sll $t6, $t1, 2
    addu $t6, $t6, $s2
    lw $t7, 0($t6)

    # 当前分组不足四位则补 0
    li $v0, 11
    li $a0, 48

    li $t8, 1000
    bge $t7, $t8, check100
    syscall

check100:
    li $t8, 100
    bge $t7, $t8, check10
    syscall

check10:
    li $t8, 10
    bge $t7, $t8, printNum
    syscall

printNum:
    move $a0, $t7
    li $v0, 1
    syscall

    addiu $t1, $t1, -1
    j printLoop

Exit:
    li $v0, 10
    syscall