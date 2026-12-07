.data
arr : .word 10,35,20,80,50
.text
main:
	li $t0, 1
	la $t2, arr
	lw $t3, 0($t2)
	addiu $t1, $t3, 0
	loop:
		bge $t0, 5, end
		mul $t4, $t0, 4
		addu $t6, $t2, $t4
		lw $t5, 0($t6)
		blt $t5, $t1 , less
			move $t1, $t5
		less:
		addiu $t0, $t0, 1
		j loop
	end: