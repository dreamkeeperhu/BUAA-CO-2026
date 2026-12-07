.data
a: .space 400
b: .space 400
.text
main:
	li $v0, 5
	syscall
	move $s0, $v0
	la $s2, a
	la $s3, b
	li $t0, 0
	li $t1, 0
loopInputIA:
	bge $t0, $s0, endInputIA
	li $t1, 0
loopInputJA:
	bge $t1, $s0, endInputJA
	mul $t6, $t0, $s0
	addu $t6, $t6, $t1
	mul $t6, $t6, 4
	addu $t7, $t6, $s2
	
	li $v0, 5
	syscall
	sw $v0, 0($t7)
	
	addi $t1, $t1, 1
	j loopInputJA
endInputJA:
	addi $t0, $t0, 1
	j loopInputIA
endInputIA:
	li $t0, 0
	li $t1, 0
loopInputIB:
	bge $t0, $s0, endInputIB
	li $t1, 0
loopInputJB:
	bge $t1, $s0, endInputJB
	mul $t6, $t0, $s0
	addu $t6, $t6, $t1
	mul $t6, $t6, 4
	addu $t7, $t6, $s3
	
	li $v0, 5
	syscall
	sw $v0, 0($t7)
	
	addi $t1, $t1, 1
	j loopInputJB
endInputJB:
	addi $t0, $t0, 1
	j loopInputIB
endInputIB:
	li $t0, 0
	li $t1, 0
loopI:
	bge $t0, $s0, endI
	li $t1, 0
loopJ:
	bge $t1, $s0, endJ
	li $t2, 0
	li $t5, 0
loopK:
	bge $t2, $s0, endK
	mul $t6, $t0, $s0
	addu $t6, $t6, $t2
	mul $t6, $t6, 4
	addu $t7, $t6, $s2
	lw $t3, 0($t7)
	mul $t6, $t2, $s0
	addu $t6, $t6, $t1
	mul $t6, $t6, 4
	addu $t7, $t6, $s3
	lw $t4, 0($t7)
	mul $t6, $t3, $t4
	addu $t5, $t5, $t6
	addi $t2, $t2, 1
	j loopK
endK:
	move $a0, $t5
	li $v0, 1
	syscall
	li $a0, 32
	li $v0, 11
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
	li $v0,10
	syscall	
	
	
