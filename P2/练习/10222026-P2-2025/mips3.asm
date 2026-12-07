.data
nodeType: .space 800
fileSizeVal: .space 800
headAdj: .space 800
toEdge: .space 8000
nextEdge: .space 8000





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

.macro saveSp(%src)
	addiu $sp, $sp, -4
	sw %src, 0($sp)
.end_macro 

.macro loadSp(%dst)
	lw %dst, 0($sp)
	addiu $sp, $sp, 4
.end_macro 

.macro add_edge(%u, %v)
	setArr(%v, toEdge, $s1)
	getArr($t7, headAdj, %u)
	setArr($t7, nextEdge, $s1)
	setArr($s1, headAdj, %u)
	addiu $s1, $s1, 1
.end_macro 

.text
main:




dfs:
	# a0 = u , s2 = size , t0 = e
	getArr($t6, nodeType, $a0)
	beq $t6, 0,returnFileSizeVal
	
	li $s2, 0

	getArr($t0, headAdj, $a0)
loopE:
	beq $t0, -1, endLoopE
	saveSp($t0)
	saveSp($s2)
	saveSp($a0)
	saveSp($ra)
	getArr($a0, toEdge, $t0)
	jal dfs
	loadSp($ra)
	loadSp($a0)
	loadSp($s2)
	loadSp($t0)
	addu $s2, $s2, $a1
	getArr($t0, nextEdge, $t0)
	j loopE

endLoopE:
	move $a1, $s2
	jr $ra	
	
	
	
returnFileSizeVal:
	getArr($a1, fileSizeVal, $a0)
	jr $ra
	


# s0 = n , s1 = edgeCnt , s2 = size