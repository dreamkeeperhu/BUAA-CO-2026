.data
matrix: .space 2000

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

.macro setArr(%src, %arr, %idx)
	mul $t8, %idx, 4
	la $t9, %arr
	addu $t8, $t8, $t9
	sw %src, 0($t8)
.end_macro 

.macro getArr(%dst, %arr, %idx)
	mul $t8, %idx, 4
	la $t9, %arr
	addu $t8, $t8, $t9
	lw %dst, 0($t8)
.end_macro 

.macro get(%dst, %arr, %i, %j)
	mul $t8, %i, 20
	addu $t8, $t8, %j
	sll $t8, $t8, 2
	la $t9, %arr
	addu $t8, $t8, $t9
	lw %dst, 0($t8)
.end_macro 

.macro set(%src, %arr, %i, %j)
	mul $t8, %i, 20
	addu $t8, $t8, %j
	sll $t8, $t8, 2
	la $t9, %arr
	addu $t8, $t8, $t9
	sw %src, 0($t8)
.end_macro 

.text
mian:
	read($s0)
	read($s1)
	
	li $t0, 0
loopIni:
	bge $t0, $s0, endi
	
	li $t1, 0
loopInj:
	bge $t1, $s1, endj
	read($t6)
	set($t6, matrix, $t0, $t1)
	addiu $t1, $t1, 1
	j loopInj
endj:
	addiu $t0, $t0, 1
	j loopIni
	
endi:
	
	addiu $t0, $s0, -1
loopI:
	blt $t0, 0, endI
	
	addiu $t1, $s1, -1
loopJ:
	blt $t1, 0, endJ
	get($t6, matrix, $t0, $t1)
	beq $t6, 0, notPut
	
	addiu $t6, $t0, 1
	put($t6)
	
	li $a0, 32
	li $v0, 11
	syscall
	
	addiu $t6, $t1, 1
	put($t6)
	
	li $a0, 32
	li $v0, 11
	syscall
	
	get($t6, matrix, $t0, $t1)
	put($t6)
	
	li $v0, 11
	li $a0, 10
	syscall
	
notPut:
	
	addiu $t1, $t1, -1
	j loopJ
endJ:
	addiu $t0, $t0, -1
	j loopI
	
endI:
	li $v0, 10
	syscall

	
	
	








# s0 = n , s1 = m , t0 = i , t1 = j 




