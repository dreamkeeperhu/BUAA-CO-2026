.data
array: .space 100
used: .space 100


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

.macro getArr(%dst, %arr, %idx)
	mul $t8, %idx, 4
	la $t9, %arr
	addu $t8, $t8, $t9
	lw %dst, 0($t8)
.end_macro 

.macro setArr(%src, %arr, %idx)
	mul $t8, %idx, 4
	la $t9, %arr
	addu $t8, $t8, $t9
	sw %src, 0($t8)
.end_macro 

.macro saveSp(%src)
	addiu $sp, $sp, -4
	sw %src, 0($sp)
.end_macro 

.macro loadSp(%dst)
	lw %dst, 0($sp)
	addiu $sp, $sp, 4
.end_macro 

.text
main:
	read($s0)
	
	li $a0, 0
	jal full_reverse
	
	li $v0, 10
	syscall
	
full_reverse:

	beq $a0, $s0, printArray
	
	move $t0, $s0
loopScan:
	blt $t0, 1, endLoopScan
	getArr($t6, used, $t0)
	beq $t6, 0, nextDfs
	
	addiu $t0, $t0, -1
	j loopScan
	
nextDfs:
	setArr($t0, array, $a0)
	li $t6, 1
	setArr($t6, used, $t0)
	saveSp($a0)
	saveSp($ra)
	saveSp($t0)
	
	addiu $a0, $a0, 1
	jal full_reverse
	loadSp($t0)
	loadSp($ra)
	loadSp($a0)
	
	
	setArr($0, used, $t0)
	addiu $t0, $t0, -1
	j loopScan
	
endLoopScan:
	jr $ra

printArray:
    li $t1, 0

printLoop:
    beq $t1, $s0, printEnd

    getArr($t2, array, $t1)
    put($t2)

    li $v0, 11
    li $a0, 32
    syscall

    addiu $t1, $t1, 1
    j printLoop

printEnd:
    li $v0, 11
    li $a0, 10
    syscall

    jr $ra


# s0 = n , a0 = index , value = t0






