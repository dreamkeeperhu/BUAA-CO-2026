.data
a: .sapce 80
.text
main:
	li $v0, 5
	syscall
	move $s0, $v0
	li $v0, 5
	syscall
	move $s1, $v0
	li $t0 ,0
	la $s2, a
loopInput:
	bge $t0, $s0, endInput
	mul $t6, $t0, 4
	addu $t7, $t6, $s2
	li $v0, 5
	syscall 
	sw $v0, 0($t7)
	addiu $t0 ,$t0, 1
	j loopInput
endInput:
	li $a0, 0
	move $a1, $s1
	jal solve
solve:
	beq $a1, 0, return1
	bge $a0, $s0, return0
	blt $a1, 0, return0

	addiu $sp, $sp, -16
	sw $a0, 0($sp)
	sw $a1, 4($sp)
	sw $ra, 8($sp)

	# solve(i+1, rest-a[i])
	mul $t6, $a0, 4
	addu $t7, $t6, $s2
	lw $t7, 0($t7)

	addiu $a0, $a0, 1
	subu $a1, $a1, $t7
	jal solve

	sw $v0, 12($sp)

	# solve(i+1, rest)
	lw $a0, 0($sp)
	lw $a1, 4($sp)
	addiu $a0, $a0, 1
	jal solve

	lw $t0, 12($sp)
	addu $v0, $t0, $v0

	lw $ra, 8($sp)
	addiu $sp, $sp, 16
	jr $ra

return1:
	li $v0, 1
	jr $ra

return0:
	li $v0, 0
	jr $ra