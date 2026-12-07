.data
arr : .space 500
.text
main:
	li $v0, 5
	syscall
	move $t0, $v0 #t0 = n
	li $v0, 5
	la $t6, arr #t6 = arr.add
	syscall
	move $t1, $v0 #t1 = m
	li $t2, 0 #t2 = i
	li $t3, 0 #t3 = j
	loopI:
		bge $t2, $t0, endI
		li $t3, 0
		loopJ:
			bge $t3, $t1, endJ
			li $v0, 5
			syscall
			move $t5, $v0 #t5 = cin
			mul $t7, $t2, $t1 #t7 = i*m
			addu $t7, $t7, $t3 #t7 = i*m + j
			mul $s0, $t7, 4 #s0 = (i*m + j) * 4
			addu $s1, $t6, $s0 #s1 = arr[i][j].add
			sw $t5, 0($s1)
			addiu $t3, $t3, 1
			j loopJ
		endJ:
		addiu $t2, $t2, 1
		j loopI
	endI:
	li $t2, 0
	li $t3, 0
	loopI2:
		bge $t2, $t0, endI2
		li $t3, 0
		loopJ2:
			li $k0, 0
			li $k1, 0
			bge $t3, $t1, endJ2
			li $t7, 0
			mul $s0, $t2, $t1
			addu $s0, $s0, $t3
			mul $s0, $s0, 4
			addu $s0, $s0, $t6
			sw $s1, 0($s0)
			loopK1:
				bge $t7, $t1, endK1
				mul $s0, $t2, $t1
				addu $s0, $s0, $t7
				mul $s0, $s0, 4
				addu $s0, $s0, $t6
				sw $s2, 0($s0)
				blt $s2, $s1 , Not
				j loopK1
			endK1:
			loopK2:
				#buxiangzaixie
				bge $t7, $t0, endK2
			endK2:
			addiu $t3, $t3, 1
			Not: j loopJ2
			li $a0, $1
			li $v0, 1
			syscall
		endJ2:
	endI2