.data 
a : .word 50
.text
main:
	la $t0, a
	lw $t1, 0($t0)
	addiu $t1, $t1, 5
	sw $t1, 0($t0)
