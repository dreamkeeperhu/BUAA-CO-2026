.data
arrA: .space 500
arrB: .space 500
.text
main:
	la $s2, arrA
	la $s3, arrB
	li $v0, 5
	syscall
	move $s0, $v0
	li $t0, 0
loopInputA:
	bge $t0, $s0, inputA
	li $v0, 5
	syscall
	mul $t6, $t0, 4
	addu $t7, $t6, $s2
	sw $v0, 0($t7)
	addiu $t0, $t0, 1
	j loopInputA
inputA:
	li $t0, 0
	li $v0, 5
	syscall
	move $s1, $v0
loopInputB:
	bge $t0, $s1, inputB
	li $v0, 5
	syscall
	mul $t6, $t0, 4
	addu $t7, $t6, $s3
	sw $v0, 0($t7)
	addiu $t0, $t0, 1
	j loopInputB
inputB:
	li $t0, 0
	li $t1, 0
	
loopOutput:
	bge $t0, $s0, outputRestB
	bge $t1, $s1, outputRestA
	mul $t6, $t0, 4
	addu $t7, $t6, $s2
	lw $t2, 0($t7)
	mul $t6, $t1, 4
	addu $t7, $t6, $s3
	lw $t3, 0($t7)
	bgt $t3, $t2, outputA
	j outputB 
outputA:
	move $a0, $t2
	li $v0, 1
	syscall
	addiu $t0, $t0, 1
	j loopOutput
outputB:
	move $a0, $t3
	li $v0, 1
	syscall
	addiu $t1, $t1, 1
	j loopOutput
outputRestA:
	bge $t0, $s0, Done
	mul $t6, $t0, 4
	addu $t7, $t6, $s2
	lw $t7, 0($t7)
	move $a0, $t7
	li $v0, 1
	syscall
	addiu $t0, $t0, 1
	j outputRestA
	
outputRestB:	
	bge $t1, $s1, Done
	mul $t6, $t1, 4
	addu $t7, $t6, $s3
	lw $t7, 0($t7)
	move $a0, $t7
	li $v0, 1
	syscall
	addiu $t1, $t1 ,1
	j outputRestB
	
Done:
	li $v0, 10
	syscall