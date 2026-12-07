.text
main:
	li $v0, 5
	syscall
	move $s0, $v0
	li $t0, 4
	li $t1, 100
	li $t2, 400
	div $s0, $t0
	mfhi $t6
	bne $t6, 0, notRun
	div $s0, $t1
	mfhi $t6	
	bne $t6, 0, Run
	div $s0, $t2
	mfhi $t6
	beq $t6, 0, Run
	j notRun
notRun:
	li $a0, 0
	li $v0, 1
	syscall
	li $v0, 10
	syscall
Run:	
	li $a0, 1
	li $v0, 1
	syscall
	li $v0, 10
	syscall