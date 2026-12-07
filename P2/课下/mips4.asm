.data 
a: .space 100
b: .space 100
.text
# a : symbel b : array 
# s2   	     s3
main:
	li $v0, 5
	syscall
	move $s0, $v0
	li $a0, 0
	la $s2, a
	la $s3, b
	jal FullArray
	li $v0, 10
	syscall
FullArray:
	bge $a0, $s0, Put
	li $t0, 0
loopI:
	bge $t0, $s0, endI
	mul $t6, $t0, 4
	addu $t6, $t6, $s2
	lw $t7, 0($t6)
	beq $t7, 0, Eq0
	addi $t0, $t0, 1
	j loopI
Eq0:
	li $t7, 1
	sw $t7, 0($t6)
	mul $t6, $a0, 4
	addu $t6, $t6, $s3
	addiu $t7, $t0, 1
	sw $t7, 0($t6)
	addiu $sp, $sp, -12
	sw $t0, 0($sp)
	sw $a0, 4($sp)
	sw $ra, 8($sp)
	addiu $a0, $a0, 1
	jal FullArray
	lw $t0, 0($sp)
	lw $a0, 4($sp)
	lw $ra, 8($sp)
	addiu $sp, $sp, 12
	mul $t6, $t0, 4
	addu $t6, $t6, $s2
	li $t7, 0
	sw $t7, 0($t6)
	addiu $t0, $t0, 1
	j loopI

endI:
	jr $ra
	
	
	
Put:
	li $t0, 0
loopPut:
	bge $t0, $s0, endPut
	mul $t6, $t0, 4
	addu $t6, $t6, $s3
	lw $a0, 0($t6)
	li $v0, 1
	syscall
	li $a0, 32
	li $v0, 11
	syscall
	addi $t0, $t0, 1
	j loopPut
endPut:
	li $v0, 11
	li $a0, 10
	syscall
	jr $ra 
	