.data
a: .space 600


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
	readNum($s0)
	
	li $t0, 0
loopInput:
	bge $t0, $s0, endInput
	readNum($t6)
	setArr($t6, a, $t0)
	addiu $t0, $t0, 1
	j loopInput
endInput:
	
	readNum($s1)
	
	li $t0, 0
loopQ:
	bge $t0, $s1, endQ
	readNum($a0)
	jal binary_search
	putNum($a1)
	
	li $v0, 11
	li $a0, 10
	syscall
	
	addiu $t0, $t0, 1
	j loopQ
endQ:
	li $v0, 10
	syscall
	
	
binary_search:
	 
	 li $t1, 0
	 addiu $t2, $s0, -1

whileLoop:
	 bgt $t1, $t2, return1
	 
	 # t6 = high - low / 2
	 subu $t6, $t2, $t1
	 
	 # t6 = mid
	 addu $t6, $t6, $t1
	 div $t6, $t6, 2
	 getArr($t7, a, $t6)
	 beq $t7, $a0, returnMid
	 blt $t7, $a0, case1
	 j case2

returnMid:
	move $a1, $t6
	jr $ra

case1:
	addiu $t1, $t6, 1
	j whileLoop

case2:
	addiu $t2, $t6, -1
	j whileLoop
	
	 


return1:
	li $a1, -1
	jr $ra
	
	
	
# s0 = n , s1 = q , $a0 = key , $t0 = i , $t1 = low , $t2 =  high , 




