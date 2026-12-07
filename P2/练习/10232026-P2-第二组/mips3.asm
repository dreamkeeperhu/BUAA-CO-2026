.data
G: .space 400
book: .space 400



.macro getArr (%dst, %arr, %idx)
	la $t8, %arr
	mul $t9, %idx, 4
	addu $t9, $t9, $t8
	lw %dst, 0($t9)
.end_macro

.macro setArr (%src, %arr, %idx)
	la $t8, %arr
	mul $t9, %idx, 4
	addu $t9, $t9, $t8
	sw %src, 0($t9)
.end_macro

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

.macro saveSp(%src)
	addiu $sp, $sp, -4
	sw %src, 0($sp)
.end_macro 

.macro loadSp(%dst)
	lw %dst, 0($sp)
	addiu $sp, $sp, 4
.end_macro 

.macro setIJ(%src, %arr, %i, %j)
	mul $t8, %i, $s0
	addu $t8, $t8, %j
	mul $t8, $t8, 4
	la $t9, %arr
	addu $t8, $t8, $t9
	sw %src, 0($t8)
.end_macro 

.macro getIJ(%dst, %arr, %i, %j)
	mul $t8, %i, $s0
	addu $t8, $t8, %j
	mul $t8, $t8, 4
	la $t9, %arr
	addu $t8, $t8, $t9
	lw %dst, 0($t8)
.end_macro 


.text
main:
	read($s0)
	read($s1)

	li $t0, 0
loopInput:
	bge $t0, $s1, endInput
	read($t1)
	read($t2)
	addiu $t1, $t1, -1
	addiu $t2, $t2, -1
	li $t6, 1
	setIJ($t6, G, $t1, $t2)
	setIJ($t6, G, $t2, $t1)
	addiu $t0, $t0, 1
	j loopInput
endInput:

	li $a0, 0
	jal dfs
	
	put($a1)
	
	li $v0, 10
	syscall

# s0 = n , s1 = m , t0 = i , t1 = x , t2 = y 


dfs:
	
	li $t6, 1
	setArr($t6, book, $a0)
	
	li $t1, 1
	
	li $t0, 0
loop1:
	bge $t0, $s0, end1
	getArr($t6, book, $t0)
	and $t1, $t1, $t6
	addiu $t0, $t0, 1
	j loop1
end1:
	
	bne $t1, 1, cont
	getIJ($t6, G, $a0, $0)
	bne $t6, 1, cont
	li $a1, 1
	jr $ra

cont:
	
	li $t0, 1
loop2:
	bge $t0, $s0, end2
	getArr($t6, book, $t0)
	bne $t6, 0, notDfs
	getIJ($t6, G, $a0, $t0)
	beq $t6, 0, notDfs
	
	saveSp($t0)
	saveSp($a0)
	saveSp($ra)
	move $a0, $t0
	jal dfs
	loadSp($ra)
	loadSp($a0)
	loadSp($t0)
	addiu $t0, $t0, 1
	j loop2

notDfs:
	addiu $t0, $t0, 1
	j loop2
	
	
end2:
	setArr($0, book, $a0)
	jr $ra
	
	
# s0 = n , s1 = m , a0 = x , t0 = i , t1 = flag , a1 = ans









