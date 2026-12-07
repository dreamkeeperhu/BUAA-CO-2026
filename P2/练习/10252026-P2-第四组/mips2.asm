.data
digits: .space 200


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

.macro save(%src)
	addiu $sp, $sp, -4
	sw %src, 0($sp)
.end_macro 

.macro load(%dst)
	lw %dst, 0($sp)
	addiu $sp, $sp, 4
.end_macro 


.text
main:
	read($s0)
	read($s1)
	
# splitDigits
	li $s3, 0
	bne $s0, 0, notInit0
	
	setArr($0, digits, $s3)
	addiu $s3, $s3, 1

notInit0:
	
loopWhileValue:
	ble $s0, 0, endWhileValue
	
	li $t6, 10
	div $s0, $t6
	mfhi $t6
	mflo $s0
	setArr($t6, digits, $s3)
	addiu $s3, $s3, 1
	j loopWhileValue
endWhileValue:

	li $t0, 0
	addiu $t1, $s3, -1
loopIJ:
	bge $t0, $t1, endIJ
	getArr($t6, digits, $t0)
	getArr($t7, digits, $t1)
	setArr($t7, digits, $t0)
	setArr($t6, digits, $t1)
	addiu $t0, $t0, 1
	addiu $t1, $t1, -1
	j loopIJ
endIJ:
	
	li $t0, 0
loopI1:
	bge $t0, $s1, endI1
	
	li $t2, 0
loopPos:
	addiu $t6, $s3, -1
	bge $t2, $t6, endPos
	
	getArr($t6, digits, $t2)
	addiu $t5, $t2, 1
	getArr($t7, digits, $t5)
	bgt $t6, $t7, endPos
	
	addiu $t2, $t2, 1
	j loopPos
endPos:
	
	move $t1, $t2
loopJ:
	addiu $t6, $s3, -1
	bge $t1, $t6, endJ
	
	addiu $t6, $t1, 1
	getArr($t7, digits, $t6)
	setArr($t7, digits, $t1)
	
	addiu $t1, $t1, 1
	j loopJ
endJ:

	addiu $s3, $s3, -1
	
	addiu $t0, $t0, 1
	j loopI1

endI1:
	
	li $s2, 0
	
	li $t0, 0
loopI2:
	bge $t0, $s3, endI2
	mul $s2, $s2, 10
	getArr($t6, digits, $t0)
	addu $s2, $s2, $t6
	
	addiu $t0, $t0, 1
	j loopI2
endI2:
	
	put($s2)
	
	li $v0, 11
	li $a0, 10
	syscall
	
	li $v0, 10
	syscall
	
	
# s0 = value , s1 = removeCount , s2 = answer , s3 = len , t0 = i , t1 = j , t2 = pos
	
	
	
	
	
	
	
	








