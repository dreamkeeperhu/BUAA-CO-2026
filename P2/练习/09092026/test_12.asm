.data
graph: .space 400
visited: .space 40
.text 
main:
	li $v0, 5
	syscall
	move $s0, $v0
	li $t0, 0
	li $t1, 0
	la $s2, graph
	li $s3, visit
	loopI:
	 bge $t0, $s0, endI
	 	loopJ:
	 	bge $t1, $s0, endJ
	 		li $v0, 5
			syscall
			mul $t6, $t0, $s0
			addu $t6, $t6, $t1
			mul $t6, $t6, 4
			addu $t7, $t6, $s2
			sw $v0, 0($t7)
	 		addiu $t1, $t1, 1
	 		j loopJ
	 	endJ:
	 	addiu $t0, $t0, 1
	 	j loopI
	 endI:
	 li $a0, 0
	 jal dfs
	 
	 li $v0, 10
	 syscall
	 
dfs:
	
	mul $t6, $a0, 4 
	addu $t6, $t6, $s3
	li $t6, 1
	li $v0, 1
	syscall
	loop_dfs_i: 
	beq $t0, 1, end_dfs_i
		mul $t6, $a0, $s0
		addu $t6, $t6, $t0
		addu $t6, $s2, $t6
		lw $t7, 0($t6)
		bne $t7, 1, not_ava
			bne $t7, 0, not_ava
				addiu $sp, $sp, -12
				sw $t0, 0($sp)
				sw $a0, 4($sp)
				sw $ra, 8($sp)
				li $a0, $t0
				jal dfs
				lw $t0, 0($sp)
				lw $a0, 4($sp)
				lw $ra, 8($sp)
				addiu $sp, $sp, 12
				addu $t0, $t0, 1
				j loop_dfs_i
		not_ava: addu $t0, $t0, 1
	jr $ra
	
		
	
		