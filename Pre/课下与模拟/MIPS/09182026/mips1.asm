.text
main:
# s0  = l , s1 = r , s2 = b , s3 = ans
	li $v0, 5
	syscall
	move $s0, $v0
	li $v0, 5
	syscall
	move $s1, $v0
	li $v0, 5
	syscall
	move $s2, $v0
	subu $t6, $s1, $s2
	addiu $t6, $t6, 1
	bge $t6, $s2, biggest
	div $s0, $s2
	mfhi $t6
	div $s1, $s2
	mfhi $t7
	bgt $t6, $t7, biggest
	move $a0, $t7
	li $v0, 1
	syscall
	li $v0, 11
	move $a0, 10
	syscall
	li $v0, 10 
	syscall

biggest:
	addiu $a0, $s2, -1
	li $v0, 1
	syscall
	li $v0, 11
	move $a0, 10
	syscall
	li $v0, 10 
	syscall
	
	