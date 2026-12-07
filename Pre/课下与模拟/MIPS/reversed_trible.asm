.data
arr: .space 10500
space: .asciiz " "
enter: .asciiz "\n"

.text
main:
	li $v0, 5
	syscall
	move $s0, $v0

	li $v0, 5
	syscall
	move $s1, $v0

	la $s2, arr
	mul $t2, $s0, $s1
	li $t0, 0

input:
	bge $t0, $t2, inputEnd

	li $v0, 5
	syscall

	sll $t3, $t0, 2
	addu $t4, $s2, $t3
	sw $v0, 0($t4)

	addiu $t0, $t0, 1
	j input

inputEnd:
	addiu $t0, $s0, -1

loopI:
	blt $t0, 0, endI
	addiu $t1, $s1, -1

loopJ:
	blt $t1, 0, endJ

	mul $t6, $t0, $s1
	addu $t6, $t6, $t1
	sll $t6, $t6, 2
	addu $t6, $s2, $t6

	lw $t7, 0($t6)
	beq $t7, 0, nextJ

	addiu $a0, $t0, 1
	li $v0, 1
	syscall

	la $a0, space
	li $v0, 4
	syscall

	addiu $a0, $t1, 1
	li $v0, 1
	syscall

	la $a0, space
	li $v0, 4
	syscall

	move $a0, $t7
	li $v0, 1
	syscall

	la $a0, enter
	li $v0, 4
	syscall

nextJ:
	addiu $t1, $t1, -1
	j loopJ

endJ:
	addiu $t0, $t0, -1
	j loopI

endI:
	li $v0, 10
	syscall