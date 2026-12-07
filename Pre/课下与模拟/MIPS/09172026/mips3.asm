.data
s: .space 48
t: .space 48
.text
main:
	la $s2, s
	la $s3, t
	li $v0, 5
	syscall
	move $s0, $v0
	li $t0, 0
InS:
	bge $t0, $s0, endInS
	mul $t6, $t0, 4
	addu $t7, $t6, $s2
	li $v0, 5
	syscall
	move $t8, $v0
	sw $t8, 0($t7)
	addiu $t0, $t0, 1
	j InS
endInS:
	li $v0, 5
	syscall
	move $s1, $v0
	li $t0, 0
InT:
	bge $t0, $s1, endInT
	mul $t6, $t0, 4
	addu $t7, $t6, $s3
	li $v0, 5
	syscall
	move $t8, $v0
	sw $t8, 0($t7)
	addiu $t0, $t0, 1
	j InT
endInT:
	li $a0, 0
	li $a1, 0
	jal lcs
	move $a0, $v0
	li $v0, 1
	syscall
	li $a0, 10
	li $v0, 11
	syscall
	li $v0, 10
	syscall
lcs:
	beq $a0, $s0, return0
	beq $a1, $s1, return0
	mul $t6, $a0, 4
	addu $t7, $t6, $s2
	lw $t8, 0($t7)
	move $s4, $t8
	mul $t6, $a1, 4
	addu $t7, $t6, $s3
	lw $t8, 0($t7)
	move $s5, $t8 # s4 = si , s5 = tj
	beq $s4, $s5, case1
	addiu $sp, $sp, -12
	sw $ra, 0($sp)
	sw $a0, 4($sp)
	sw $a1, 8($sp)
	addiu $a0, $a0, 1
	jal lcs
	lw $ra, 0($sp)
	lw $a0, 4($sp)
	lw $a1, 8($sp)
	addiu $sp, $sp, 12
	addiu $sp, $sp, -16
	sw $ra, 0($sp)
	sw $a0, 4($sp)
	sw $a1, 8($sp)
	sw $v0, 12($sp)
	addiu $a1, $a1, 1
	jal lcs
	move $t7, $v0
	lw $ra, 0($sp)
	lw $a0, 4($sp)
	lw $a1, 8($sp)
	lw $t6, 12($sp)
	addiu $sp, $sp, 16
	bgt $t6, $t7, case2
	j case3
case1:
	addiu $sp, $sp, -12
	sw $ra, 0($sp)
	sw $a0, 4($sp)
	sw $a1, 8($sp)
	addiu $a0, $a0, 1
	addiu $a1, $a1, 1
	jal lcs
	addiu $v0, $v0, 1
	lw $ra, 0($sp)
	lw $a0, 4($sp)
	lw $a1, 8($sp)
	addiu $sp, $sp, 12
	jr $ra
case2:
	move $v0, $t6
	jr $ra
case3:
	move $v0, $t7
	jr $ra
return0:
	li $v0, 0
	jr $ra
	
