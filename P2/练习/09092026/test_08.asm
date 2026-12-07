.data
arr : .word 10,20,30,40,50
.text
main:
	li $t1, 0
	li $t0, 0
	la $t2, arr
	loop:
		bge $t0, 5, end
		mul $t4, $t0, 4
		addu $t5, $t4, $t2
		lw $t3, 0($t5)
		addu $t1, $t1, $t3
		addiu $t0, $t0, 1
		j loop
	end: 