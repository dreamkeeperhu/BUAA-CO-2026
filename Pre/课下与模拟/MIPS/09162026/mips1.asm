.text
main:
	li $v0, 5
	syscall
	move $s0, $v0
	li $v0, 5
	syscall
	move $s2, $v0
	li $v0, 5
	syscall
	move $s3, $v0
	li $t0, 1
	li $t2, 0
loop:
	bgt $t0, $s0, endLoop
	div $t0, $s2
	mfhi $t6
	beq $t6, 0, divided
	div $t0, $s3
	mfhi $t6
	beq $t6, 0, divided
	addiu $t0, $t0, 1
	j loop
divided:
	addiu $t2, $t2, 1
	addiu $t0, $t0, 1
	j loop
endLoop:
	move $a0, $t2
	li $v0, 1
	syscall