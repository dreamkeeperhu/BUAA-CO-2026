.data 
a: .space 400
b: .space 400
.text

# s0 = m1 s1 = n1 s2 = m2 s3 = n2 $s4 = m1 - m2 + 1 $s5 = n1 - n2 + 1
# s6 = a  s7 = b
#
#
#




main:
	li $v0, 5
	syscall
	move $s0, $v0
	li $v0, 5
	syscall
	move $s1, $v0
	li $v0, 5
	syscall
	move $s2, $v0
	li $v0, 5
	syscall
	move $s3, $v0
	subu $s4, $s0, $s2
	addiu $s4, $s4, 1
	subu $s5, $s1, $s3
	addiu $s5, $s5, 1
	la $s6, a
	la $s7, b
	li $t0, 0
	mul $t1, $s0, $s1
readA:
    bge $t0, $t1, endReadA

    li $v0, 5
    syscall

    sll $t2, $t0, 2
    addu $t3, $s6, $t2
    sw $v0, 0($t3)

    addiu $t0, $t0, 1
    j readA

endReadA:
    # 读入 B，共 m2*n2 个整数
    li $t0, 0
    mul $t1, $s2, $s3

readB:
    bge $t0, $t1, endReadB

    li $v0, 5
    syscall

    sll $t2, $t0, 2
    addu $t3, $s7, $t2
    sw $v0, 0($t3)

    addiu $t0, $t0, 1
    j readB

endReadB:	
li $t0, 0
li $t1, 0
loopI:
	bge $t0, $s4, endI
	li $t1, 0
loopJ:
	bge $t1, $s5, endJ
	li $t2, 0
	li $t4, 0 # t4 = ans
loopK:
	bge $t2, $s2, endK
	li $t3, 0
loopL:
	bge $t3, $s3, endL
	addu $t6, $t0, $t2
	mul $t6, $t6, $s1
	addu $t6, $t6, $t1
	addu $t6, $t6, $t3
	mul $t6, $t6, 4
	addu $t6, $t6, $s6
	lw $t7, 0($t6)
	mul $t6, $t2, $s3
	addu $t6, $t6, $t3
	mul $t6, $t6, 4
	addu $t6, $t6, $s7
	lw $t8, 0($t6)
	mul $t9, $t7, $t8
	addu $t4, $t4, $t9
	addi $t3, $t3, 1
	j loopL
endL:
	addi $t2, $t2, 1
	j loopK
endK:
	move $a0, $t4
	li $v0, 1
	syscall
	li $v0, 11
	li $a0, 32
	syscall
	addi $t1, $t1, 1
	j loopJ
endJ:
	li $v0, 11
	li $a0, 10
	syscall
	addi $t0, $t0, 1
	j loopI
endI:
	li $v0, 10
	syscall
	
	