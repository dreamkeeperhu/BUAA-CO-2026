.data 
a: .space 100
.text
main:
	li $v0, 5
	syscall
	move $s0, $v0
	la $s2, a
	li $t0, 0
loopI:
	bge $t0, $s0, endI
	li $v0, 12
	syscall 
	addu $t7, $s2, $t0
	sb $v0, 0($t7)
	addu $t0, $t0, 1
	j loopI
endI:
	li $t0, 0
	addiu $t6, $s0, -1
	move $t1, $t6
loop:
	bge $t0, $t1, Huiwen
	addu $t6, $t0, $s2
	lb $t3, 0($t6)
	addu $t6, $t1, $s2
	lb $t4, 0($t6)
	bne $t3, $t4, notHuiwen
	addi $t0, $t0, 1
	addi $t1, $t1, -1
	j loop
Huiwen:
	li $v0, 1
	li $a0, 1
	syscall
	li $v0, 10
	syscall
notHuiwen:
	li $v0, 1
	li $a0, 0
	syscall
	li $v0, 10
	syscall