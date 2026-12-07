.data
path: .space 100
count: .asciiz "count="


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
	
	li $a0, 1
	move $a1, $s0
	li $a2, 0
	jal dfs
	
	la $a0, count
	li $v0, 4
	syscall
	
	
	put($a3)
	
	li $v0, 10
	syscall
	
dfs:
	li $t1, 0
	
	move $t0, $a0
loopV:
	bgt $t0, $a1, endV
	setArr($t0, path, $a2)
	beq $t0, $a1, case1
	j case2
	
endCase:
	addiu $t0, $t0, 1
	j loopV
	
endV:
	move $a3, $t1
	jr $ra
	
case1:	
	bge $a2, 1, emit
	j endCase

emit:
	li $t2, 0
loopI:
	bgt $t2, $a2, endI
	
	addiu $t2, $t2, 1
	j loopI
endI:
	addiu $t1, $t1, 1
	j endCase
	
case2:
	save($a0)
	save($a1)
	save($a2)
	save($ra)
	save($t0)
	save($t1)
	move $a0, $t0
	subu $a1, $a1, $t0
	addiu $a2, $a2, 1
	
	jal dfs
	
	load($t1)
	addu $t1, $t1, $a3
	load($t0)
	load($ra)
	load($a2)
	load($a1)
	load($a0)
	j endCase
	
	
# a0 = lo , a1 = rest , a2 = depth , t0 = v , t1 = count , t2 = i
	
	
	
	
	
	
# s0 = n
	
	
	
	
	
	
	
	
	
	