.data
sum: .space 400

.macro setArr(%src, %arr, %idx)
	la $t9, %arr
	mul $t8, %idx, 4
	addu $t8, $t8, $t9
	sw %src, 0($t8)
.end_macro 

.macro getArr(%dst, %arr, %idx)
	la $t9, %arr
	mul $t8, %idx, 4
	addu $t8, $t8, $t9
	lw %dst, 0($t8)
.end_macro 

.macro readNum(%dst)
	li $v0, 5
	syscall
	move %dst, $v0
.end_macro 

.macro putNum(%src)
	li $v0, 1
	move $a0, %src
	syscall
.end_macro 

.text
main:
# s0 = n , s1 = m , t0 = i , t1 = j , t2 = t , t3 = value
	readNum($s0)
	readNum($s1)
	
	li $t0, 0
loopI1:
	bge $t0, $s0, endI1
	li $t1, 0
loopJ1:
	bge $t1, $s1, endJ1
	readNum($t3)
	mul $t6, $t0, $s1
	addu $t6, $t6, $t1
	setArr($t3, sum, $t6)
	addiu $t1, $t1, 1
	j loopJ1
endJ1:
	addiu $t0, $t0, 1
	j loopI1
endI1:



	li $t0, 0
loopI2:
	bge $t0, $s0, endI2
	li $t1, 0
loopJ2:
	bge $t1, $s1, endJ2
	readNum($t3)
	mul $t6, $t0, $s1
	addu $t6, $t6, $t1
	getArr($t4, sum, $t6)
	addu $t3, $t3, $t4
	setArr($t3, sum, $t6)
	addiu $t1, $t1, 1
	j loopJ2
endJ2:
	addiu $t0, $t0, 1
	j loopI2
endI2:
	
	
	li $t1, 0
loopJ:
	bge $t1, $s1, endJ
	li $t0, 0
loopI:
	bge $t0, $s0, endI
	bne $t0, 0, putSpace
	
	mul $t6, $t0, $s1
	addu $t6, $t6, $t1
	getArr($t3, sum, $t6)
	putNum($t3)
	addiu $t0, $t0, 1
	j loopI
	
putSpace:
	li $v0, 11
	li $a0, 32
	syscall
	
	mul $t6, $t0, $s1
	addu $t6, $t6, $t1
	getArr($t3, sum, $t6)
	putNum($t3)
	addiu $t0, $t0, 1
	j loopI
endI:
	li $v0, 11
	li $a0, 10
	syscall
	
	addiu $t1, $t1, 1
	j loopJ
endJ:
	li $v0, 10
	syscall
	
	