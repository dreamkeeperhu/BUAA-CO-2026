.data
arr: .space 100
dp: .space 100
subseq: .space 100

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

.text

# s0 = n , s1 = k , s2 = ans , s3 = m , s4 = lisLen

main:
	readNum($s0)
	
	li $t0, 0
loopInput:
	bge $t0, $s0, endInput
	readNum($t6)
	setArr($t6, arr, $t0)
	addiu $t0, $t0, 1
	j loopInput
endInput:
	
	readNum($s1)
	
# kIncreasing
	li $s2, 0
	
	li $s7, 0
loopKI:
	bge $s7, $s1, endLoopKI
	
	li $s3, 0
	
	move $t1, $s7
loopKJ:
	bge $t1, $s0, endLoopKJ
	getArr($t6, arr, $t1)
	setArr($t6, subseq, $s3)
	addiu $s3, $s3, 1
	addiu $t1, $t1, $s1
	j loopKJ
endLoopKJ:
# s0 = n , s1 = k , s2 = ans , s3 = m , s4 = lisLen
	move $a0, $s3
	
	jal computeLIS
	move $s4, $a1
	
	addu $s2, $s2, $s3
	subu $s2, $s2, $s4
	
	addiu $s7, $s7, 1
	j loopKI
	
endLoopKI:
	putNum($s2)
	li $v0, 10
	syscall
	
computeLIS:
	beq $a0, 0, return0
# a0 = m , s5 = maxLen
	
	li $s5, 1
	
	li $t0, 0
loopDp:
	bge $t0, $a0, endLoopDp
	li $t6, 1
	setArr($t6, dp, $t0)
	addiu $t0, $t0, 1
	j loopDp
endLoopDp:
	
	li $v0, 1
loopI:
	bge $t0, $a0, endloopI
	
	li $t1, 0
loopJ:
	bge $t1, $t0, endloopJ
	getArr($t6, subseq, $t0)
	getArr($t7, subseq, $t1)
	ble $t7, $t6, updateDp
	addiu $t1, $t1, 1
	j loopJ
updateDp:
	getArr($t6, dp, $t0)
	getArr($t7, dp, $t1)
	addiu $t7, $t7, 1
	bgt $t6, $t7, chooseI
	setArr($t7, dp, $t0)
	addiu $t1, $t1, 1
	j loopJ
	
chooseI:
	addiu $t1, $t1, 1
	j loopJ
	
	
endLoopJ:
	getArr($t6, dp, $t0)
	blt $s5, $t6, update
	addiu $t0, $t0, 1
	j loopI
update:
	move $s5, $t6
	addiu $t0, $t0, 1
	j loopI
endloopI:

	move $a1, $s5
	jr $ra

return0:
	li $a1, 0
	jr $ra
