.data
vis:  .space 32
path: .space 32
map:  .space 256
.text
main:
	li $v0, 5
	syscall
	move $s0, $v0
	li $v0, 5
	syscall
	move $s1, $v0
	li $t0, 0
	la $s2, map
Input:
	bge $t0, $s1, endInput
	li $v0, 5
	syscall
	move $t2, $v0
	li $v0, 5
	syscall
	move $t3, $v0
	mul $t6, $t2, $s0
	addu $t6, $t6, $t3
	mul $t6, $t6, 4
	addu $t7, $t6, $s2
	li $t8, 1
	sw $t8, 0($t7)
	mul $t6, $t3, $s0
	addu $t6, $t6, $t2
	mul $t6, $t6, 4
	addu $t7, $t6, $s2
	li $t8, 1
	sw $t8, 0($t7)
	addiu $t0, $t0, 1
	j Input 
endInput:
	la $s3, vis
	la $s4, path
	li $t8, 1
	sw $t8, ($s4)
	sw $t8, 4($s3)
	li $a0, 1
	jal dfs
	move $a0, $v0
	li $v0, 1
	syscall
	li $v0, 10
	syscall
dfs:
	beq $a0, $s0, check
	li $t0, 1
loopI:
	bgt $t0, $s0, endI
	mul $t6, $t0, 4
	addu $t7, $t6, $s3
	lw $t7, 0($t7)
	bne $t7, 0, used
	addiu $t2, $a0, -1
	mul $t6, $t2, 4
	add $t7, $t6, $s4
	lw $t8, 0($t7)
	mul $t6, $t8, $s0
	addu $t7, $t6, $t0
	mul $t7, $t7, 4
	addu $t7, $t7, $s2 
	lw $t8, 0($t7)
	beq $t8, 0, used
	mul $t6, $a0, 4
	addu $t7, $t6, $s4
	move $t8, $t0
	sw $t8, 0($t7)
	mul $t6, $t0, 4
	addu $t7, $t6, $s3
	li $t8, 1
	sw $t8, 0($t7)
	addiu $sp, $sp, -12
	sw $ra, 0($sp)
	sw $a0, 4($sp)
	sw $t0, 8($sp)
	addiu $a0, $a0, 1
	jal dfs
	lw $ra, 0($sp)
	lw $a0, 4($sp)
	lw $t0, 8($sp)
	addiu $sp, $sp, 12
	beq $v0, 1, return1
	mul $t6, $t0, 4
	addu $t7, $t6, $s3
	li $t8, 0
	sw $t8, 0($t7)
	addiu $t0, $t0, 1
	j loopI
endI:
	j return0
used:
	addiu $t0, $t0, 1
	j loopI
check:
	addiu $t2, $s0, -1
	mul $t6, $t2, 4
	add $t7, $t6, $s4
	lw $t8, 0($t7)
	mul $t6, $t8, $s0
	addiu $t7, $t6, 1
	mul $t7, $t7, 4
	addu $t7, $t7, $s2 
	lw $t8, 0($t7)
	beq $t8, 1, return1
	j return0
return1:
	li $v0, 1
	jr $ra
return0:
	li $v0, 0
	jr $ra
	