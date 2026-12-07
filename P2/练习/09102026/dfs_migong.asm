.data
map : .space 400
vis : .space 400
.text
main:
	li $v0, 5
	syscall
	move $s0, $v0
	li $v0, 5
	syscall
	move $s1, $v0
	la $s2, map
	la $s3, vis
	li $t0, 0
loop_in_i:
	bge $t0, $s0, end_in_i
	li $t1, 0
loop_in_j:
	bge $t1, $s1, end_in_j
	mul $t6, $t0, $s1
	addu $t6, $t6, $t1
	mul $t6, $t6, 4
	addu $t7, $t6, $s2
	li $v0, 5
	syscall
	move $t6, $v0
	sw $t6, 0($t7)
	addiu $t1, $t1, 1
	j loop_in_j
end_in_j:	
	addiu $t0, $t0, 1
	j loop_in_i
end_in_i:
	li $a0, 0
	li $a1, 0
	jal dfs
	move $a0, $v0
	li $v0, 1
	syscall
	li $v0, 10
	syscall
dfs:
	bge $a0, $s0, fail_check
	bge $a1, $s1, fail_check
	blt $a0, 0, fail_check
	blt $a1, 0, fail_check
	mul $t6, $a0, $s1
	addu $t6, $t6, $a1
	mul $t6, $t6, 4
	addu $t7, $t6, $s2
	lw $t7, 0($t7)
	beq $t7, 1, fail_check
	addu $t7, $t6, $s3
	lw $t7, 0($t7)
	beq $t7, 1, fail_check
	addiu $t7, $a0, 1
	bne $t7, $s0, equal_n
	j not_equal
equal_n:
	addiu $t7, $a1, 1
	bne $t7, $s0, equal_m
	j not_equal
equal_m:
	li $v0, 1
	ja $ra
not_equal:
	addu $t7, $t6, $s3
	li $t8, 1
	sw $t8, 0($t7)
	addiu $sp, $sp, -16
	sw $ra, 0($sp)
	sw $a0, 4($sp)
	sw $a1, 8($sp)
	sw $zero, 12($sp)
	addiu $a0, $a0, 1
	jal dfs
	lw $t8, 12($sp)
	addu $t8, $t8, $v0
	sw $t8, 12($sp)
	addu $t8, $t8, $v0
	addiu $a0, $a0, -2
	jal dfs
	lw $t8, 12($sp)
	addu $t8, $t8, $v0
	sw $t8, 12($sp)
	addu $t8, $t8, $v0
	addiu $a0, $a0, 1
	addiu $a1, $a1, 1
	jal dfs
	lw $t8, 12($sp)
	addu $t8, $t8, $v0
	sw $t8, 12($sp)
	addu $t8, $t8, $v0
	addiu $a1, $a1, -1
	jal dfs
	lw $t8, 12($sp)
	addu $t8, $t8, $v0
	sw $t8, 12($sp)
	lw $ra, 0($sp)
	lw $a0, 4($sp)
	lw $a1, 8($sp)
	addiu $sp, $sp, 12
	move $v0, $t8
	ja $ra
fail_check:
	li $v0, 0
	ja $ra

	
	