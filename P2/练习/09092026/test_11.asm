.data
arr: .space 500
.text
main:
	li $v0, 5
	syscall
	move $s0, $v0
	li $v0, 5
	syscall
	move $s1, $v0
	li $t0, 0
	addiu $t6, $s0, -1 
	move $t1, $t6
	la $s2, arr
	li $t0, 0
	loop_cin:
	bge $t0, 
	loop: 
	bge $t0, $t1, end
		mul $t2, $t0, 4
		addu $t3, $s2, $t2
		lw $t4, 0($t3)
		mul $t2, $t1, 4
		mul $t6, $s0, 4
		addu $t5, $s2, $t6
		subu $t6, $s0, $t1
		mul $t6, $t6, 4
		subu $t5, $t5, $t6 
		lw $t5, 0($t5)
		addu $t6, $t4, $t5
		bgt $t6, $s1, greater
		blt $t6, $s1, less
		move $a0, $t4
		li $v0, 10
		syscall
		li $a0, 11
		li $v0, 10
		syscall
		move $a0, $t5
		li $v0, 10
		syscall
		loop_change_i:
		move $t6, $t4
		addiu $t0, $t0, 1
		bge $t0, $t1, end
		mul $t2, $t0, 4
		addu $t3, $s2, $t2
		lw $t4, 0($t3)
		beq $t4, $t6, loop_change_i
		loop_change_j:
		move $t7, $t5
		addiu $t1, $t1, -1
		bge $t0, $t1, end
		mul $t6, $s0, 4
		addu $t5, $s2, $t6
		subu $t6, $s0, $t1
		mul $t6, $t6, 4
		subu $t5, $t5, $t6 
		lw $t5, 0($t5)
		beq $t5, $t7, loop_change_j
		greater:
			subu $t1, $t1, 1
			j end_cmp
		less:
			addu $t0, $t0, 1
			j end_cmp
		end_cmp:
		j loop
	end:
		