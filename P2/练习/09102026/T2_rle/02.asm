.data
str: .space 200

.text
main:
	li $v0, 8
	la $a0, str
	li $a1, 200
	syscall

	li $t0, 0
	la $s2, str

loopScan:
	addu $t6, $s2, $t0
	lb $t2, 0($t6)

	beq $t2, $zero, end
	beq $t2, 10, end

	move $t1, $t0
	addu $t7, $s2, $t1

loopEqual:
	lb $t3, 0($t7)

	bne $t2, $t3, notEqual

	addiu $t1, $t1, 1
	addiu $t7, $t7, 1
	j loopEqual

notEqual:
	move $a0, $t2
	li $v0, 11
	syscall

	subu $a0, $t1, $t0
	li $v0, 1
	syscall

	move $t0, $t1
	j loopScan

end:
	li $a0, 10
	li $v0, 11
	syscall

	li $v0, 10
	syscall