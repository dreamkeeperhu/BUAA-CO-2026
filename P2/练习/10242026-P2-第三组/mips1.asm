.macro read(%dst)
	li $v0, 5
	syscall
	move %dst, $v0
.end_macro 

.macro put(%src)
	li $v0, 1
	move $a0, %src
	syscall
.end_macro 

.macro getArr(%dst, %arr, %idx)
	mul $t8, %idx, 4
	la $t9, %arr
	addu $t8, $t8, $t9
	lw %dst, 0(%t8)
.end_macro 

.macro setArr(%src, %arr, %idx)
	mul $t8, %idx, 4
	la $t9, %arr
	addu $t8, $t8, $t9
	sw %src, 0(%t8)
.end_macro 

.text
main:
	read($s1)
	read($s0)
	
	move $t0, $s1
loop:
	bgt $t0, $s0, endLoop
	
	div $t1, $t0, 100
	
	div $t6, $t0, 10
	li $t5, 10
	div $t6, $t5
	mfhi $t2
	
	div $t0, $t5
	mfhi $t3
	
	# t7 = sum
	li $t7, 0
	
	mul $t6, $t1, $t1
	mul $t6, $t6, $t1
	addu $t7, $t7, $t6
	
	mul $t6, $t2, $t2
	mul $t6, $t6, $t2
	addu $t7, $t7, $t6
	
	mul $t6, $t3, $t3
	mul $t6, $t6, $t3
	addu $t7, $t7, $t6
	
	bne $t7, $t0, notEq
	put($t0)
	li $v0, 11
	li $a0, 10
	syscall
	li $s2, 1
	
	addiu $t0, $t0, 1
	j loop

notEq:
	addiu $t0, $t0, 1
	j loop

endLoop:
	beq $s2, 0, put1
	li $v0, 10
	syscall

put1:
	li $v0, 1
	li $a0, -1
	syscall



# s0 = n , s1 = m , s2 = found , t0 = value , t1 = hunderds, t2 = tens , t3 = ones





