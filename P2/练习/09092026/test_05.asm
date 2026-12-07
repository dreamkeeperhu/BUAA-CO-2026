.data 
arr: .word 10,20,30,40
.text
main:
	la $t0, arr
	lw $t1, 0($t0)
	lw $t2, 4($t0)
	lw $t3, 8($t0)
	li $t4, 32
	sw $t4, 8($t0)