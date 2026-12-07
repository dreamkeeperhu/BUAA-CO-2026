.text
main:
	li $v0, 5
	syscall
	move $s2, $v0
	li $v0, 5
	syscall
	move $s0, $v0
	li $v0, 5
	syscall
	move $s3, $v0
	div $s2, $s3
	mfhi $s2
	li $t2, 1
	div $t2, $s3
	mfhi $t2
loop:
	ble $s0, 0, endLoop
	li $t6, 2
	div $s0, $t6
	mfhi $t6
	beq $t6, 0, equal
	mul $t2, $t2, $s2
	div $t2, $s3
	mfhi $t2
equal:
	mul $s2, $s2, $s2
	div $s2, $s3
	mfhi $s2
	srl $s0, $s0, 1
	j loop
endLoop:
	move $a0, $t2
	li $v0, 1
	syscall
	li $v0, 10
	syscall