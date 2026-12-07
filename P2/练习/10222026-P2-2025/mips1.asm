.text
main:
	# input n
	li $v0, 5
	syscall
	move $s0, $v0
	
	# s1 = bext_x , s2 = besy_y
	li $s1, 0
	li $s2, 0
	li $t0, 0
loopI:
	bge $t0, $s0, endI
	# t1 = x , t2 = y
	
	li $v0, 5
	syscall
	move $t1, $v0
	
	li $v0, 5
	syscall
	move $t2, $v0
	
	
	beq $t1, 0, cont
	beq $t2, 0, cont
	
	bgt $t1, 0, cond1
	blt $t1, 0, cond2
	j cont

cond1:
	blt $t2, 0, next
	j cont

cond2:
	bgt $t2, 0, next
	j cont

next:
	# t4 = ax , t5 = ay
	move $t4, $t1
	bge $t4, 0, Xgte0
	subu $t4, $0, $t1
	
Xgte0:	

	move $t5, $t2
	bge $t5, 0, Ygte0
	subu $t5, $0, $t2

Ygte0:
	#t8 = last_hi
	mul $t7, $s1, $s2
	mfhi $t8
	#t9 = cur_hi
	mul $t7, $t4, $t5
	mfhi $t9
	bgt $t9, $t8, update
	
	#t8 = last_lo
	mul $t7, $s1, $s2
	mflo $t8
	#t9 = cur_lo
	mul $t7, $t4, $t5
	mflo $t9
	bgt $t9, $t8, update
	j cont
	
update:
	move $s1, $t4
	move $s2, $t5
	j cont
	
cont:
	addiu $t0, $t0, 1
	j loopI

endI:
	li $v0, 1
	move $a0, $s1
	syscall
	
	li $a0, 32
	li $v0, 11
	syscall
	
	li $v0, 1
	move $a0, $s2
	syscall
	
	li $v0, 11
	li $a0, 10
	syscall
	
	li $v0, 10
	syscall