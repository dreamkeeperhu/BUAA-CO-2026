# T3 · 分解求和 —— 参考实现
.data
arr:	.space 80

.text
main:
	li	$v0, 5
	syscall
	move	$a1, $v0		# rest = n
	move	$a0, $zero		# idx = 0
	li	$a2, 1			# minv = 1
	jal	dfs
	li	$v0, 10
	syscall

# dfs($a0 = idx, $a1 = rest, $a2 = minv)
dfs:
	addiu	$sp, $sp, -20
	sw	$ra, 16($sp)
	sw	$s0, 12($sp)
	sw	$s1, 8($sp)
	sw	$s2, 4($sp)
	sw	$s3, 0($sp)
	move	$s0, $a0		# idx
	move	$s1, $a1		# rest
	move	$s2, $a2		# minv
	bne	$s1, $zero, forinit
	slti	$t0, $s0, 2		# rest == 0：至少两项才输出
	bne	$t0, $zero, dfsret
	move	$a0, $s0
	jal	printseq
	j	dfsret
forinit:
	move	$s3, $s2		# v = minv
forloop:
	slt	$t0, $s1, $s3		# rest < v 就结束
	bne	$t0, $zero, dfsret
	la	$t1, arr		# arr[idx] = v
	sll	$t2, $s0, 2
	addu	$t1, $t1, $t2
	sw	$s3, 0($t1)
	addiu	$a0, $s0, 1
	subu	$a1, $s1, $s3
	move	$a2, $s3
	jal	dfs
	addiu	$s3, $s3, 1
	j	forloop
dfsret:
	lw	$ra, 16($sp)
	lw	$s0, 12($sp)
	lw	$s1, 8($sp)
	lw	$s2, 4($sp)
	lw	$s3, 0($sp)
	addiu	$sp, $sp, 20
	jr	$ra

# printseq($a0 = len)   叶函数
printseq:
	move	$t3, $a0		# 先把 len 挪走，$a0 待会儿要打字符
	move	$t0, $zero		# k
	la	$t1, arr
psloop:
	slt	$t2, $t0, $t3
	beq	$t2, $zero, psend
	beq	$t0, $zero, noplus
	li	$v0, 11
	li	$a0, 43			# '+'
	syscall
noplus:
	sll	$t2, $t0, 2
	addu	$t2, $t1, $t2
	lw	$a0, 0($t2)
	li	$v0, 1
	syscall
	addiu	$t0, $t0, 1
	j	psloop
psend:
	li	$v0, 11
	li	$a0, 10
	syscall
	jr	$ra
