.data
a: .space 400
.text
main:
	li $v0, 5
	syscall
	move $s0, $v0
	li $t0, 0
	la $s2, a
	li $s3, 0
	li $s4, 0
loop:
	bge $t0, $s0, endInput
	mul $t6, $t0, 4
	addu $t7, $t6, $s2
	li $v0, 5
	syscall
	sw $v0, $t7
	addiu $t0, $t0, 1
	j loop
endInput:
	li $t0, 0
loopI:
	bge $t0, $s0, endI
	addiu $t1, $t0, 1
loopJ:
	bge $t1, $s0, endJ
	mul $t6, $t0, 4
	addu $t7, $t6, $s2
	move $t2, $t7
	mul $t6, $t1, 4
	addu $t7, $t6, $s2
	move $t3, $t7
	lw $t3, $t3
	lw $t2, $t2
	bgt $t2, $t3, case1
	bgt $t3, $t2, case2
	j endcase
case1:
	addiu $s3, $s3, 1
	j endcase
case2:
	addiu $s4, $s4, 1
	j endcase
endcase:
	addiu $t1, $t1 ,1
	j loopJ
endJ:
	addiu $t0, $t0, 1
	j loopI
endI:
	
	
	
	