# T1 · 合并两个有序数组 —— 参考实现
.data
A:	.space 400		# 100 个字 = 400 字节
B:	.space 400

.text
main:
	li	$v0, 5
	syscall
	move	$s0, $v0		# n1
	la	$s1, A
	move	$t0, $zero
readA:	slt	$t1, $t0, $s0
	beq	$t1, $zero, readAend
	li	$v0, 5
	syscall
	sll	$t2, $t0, 2
	addu	$t2, $s1, $t2
	sw	$v0, 0($t2)
	addiu	$t0, $t0, 1
	j	readA
readAend:
	li	$v0, 5
	syscall
	move	$s2, $v0		# n2
	la	$s3, B
	move	$t0, $zero
readB:	slt	$t1, $t0, $s2
	beq	$t1, $zero, readBend
	li	$v0, 5
	syscall
	sll	$t2, $t0, 2
	addu	$t2, $s3, $t2
	sw	$v0, 0($t2)
	addiu	$t0, $t0, 1
	j	readB
readBend:
	move	$t0, $zero		# i
	move	$t1, $zero		# j
merge:
	slt	$t2, $t0, $s0		# i < n1 ?
	slt	$t3, $t1, $s2		# j < n2 ?
	or	$t4, $t2, $t3
	beq	$t4, $zero, done	# 两边都走完
	beq	$t2, $zero, takeB	# A 走完，只能取 B
	beq	$t3, $zero, takeA	# B 走完，只能取 A
	sll	$t5, $t0, 2		# 两边都有，才敢比较
	addu	$t5, $s1, $t5
	lw	$t5, 0($t5)
	sll	$t6, $t1, 2
	addu	$t6, $s3, $t6
	lw	$t6, 0($t6)
	slt	$t7, $t6, $t5		# B[j] < A[i] 才取 B，相等时取 A（稳定）
	bne	$t7, $zero, takeB
takeA:
	sll	$t5, $t0, 2
	addu	$t5, $s1, $t5
	lw	$a0, 0($t5)
	addiu	$t0, $t0, 1
	j	emit
takeB:
	sll	$t6, $t1, 2
	addu	$t6, $s3, $t6
	lw	$a0, 0($t6)
	addiu	$t1, $t1, 1
emit:
	li	$v0, 1
	syscall
	li	$v0, 11
	li	$a0, 32
	syscall
	j	merge
done:
	li	$v0, 10
	syscall
