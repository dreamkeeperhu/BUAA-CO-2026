.data
a: .space 3200
.text
main:
	li $v0, 5
	syscall
	move $s0, $v0
	li $t0, 0
	li $t1, 0
	la $s2, a
	li $s6, 0
loopInputI:
	bge $t0, $s0, endInputI
	li $t1, 0
loopInputJ:	
	bge $t1, $s0, endInputJ
	mul $t6, $t0, $s0
	addu $t6, $t6, $t1
	mul $t6, $t6, 4
	addu $t7, $t6, $s2
	li $v0, 5
	syscall
	sw $v0, 0($t7)
	addiu $t1, $t1, 1
	j loopInputJ
endInputJ:
	addiu $t0, $t0, 1
	j loopInputI
endInputI:
	li $t0, 0
loopI:	
	bge $t0, $s0, endloopI
	li $t1, 0
loopJ:
	bge $t1, $s0, endloopJ
	li $t3, 1 # t3 = ok = 1 , t2 = k, t4 = a[i][k] , t5 = a[i][j] , s6 = cnt
	li $t2, 0
loopK1:
	bge $t2, $s0, endloopK1
	mul $t6, $t0, $s0
	addu $t6, $t6, $t2
	mul $t6, $t6, 4
	addu $t7, $t6, $s2
	lw $t4, 0($t7)
	mul $t6, $t0, $s0
	addu $t6, $t6, $t1
	mul $t6, $t6, 4
	addu $t7, $t6, $s2
	lw $t5, 0($t7)
	blt  $t4, $t5, ok0
	addiu $t2, $t2, 1
	j loopK1
endloopK1:
	li $t2, 0
loopK2:
	bge $t2, $s0, endloopK2
	mul $t6, $t2, $s0
	addu $t6, $t6, $t1
	mul $t6, $t6, 4
	addu $t7, $t6, $s2
	lw $t4, 0($t7)
	mul $t6, $t0, $s0
	addu $t6, $t6, $t1
	mul $t6, $t6, 4
	addu $t7, $t6, $s2
	lw $t5, 0($t7)
	bgt  $t4, $t5, ok0
	addiu $t2, $t2, 1
	j loopK2
endloopK2:
ok1:
	addiu $s6, $s6, 1
	addiu $t1, $t1, 1
	j loopJ
ok0:
	addiu $t1, $t1, 1
	j loopJ
endloopJ:
	addiu $t0, $t0, 1
	j loopI
endloopI:
	move $a0, $s6
	li $v0, 1
	syscall
	li $a0, 10
	li $v0, 11
	syscall
	li $v0, 10
	syscall
	
	
	
	
	

	