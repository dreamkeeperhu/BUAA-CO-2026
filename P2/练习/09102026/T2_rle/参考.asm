# T2 · 游程编码 —— 参考实现
.data
buf:	.space 200

.text
main:
	li	$v0, 8
	la	$a0, buf
	li	$a1, 200
	syscall
	la	$s0, buf
	move	$t0, $zero		# i
outer:
	addu	$t1, $s0, $t0
	lb	$t2, 0($t1)		# c = s[i]
	beq	$t2, $zero, fin		# '\0'
	li	$t3, 10
	beq	$t2, $t3, fin		# '\n'
	addiu	$t4, $t0, 1		# j = i + 1
inner:
	addu	$t5, $s0, $t4
	lb	$t6, 0($t5)
	bne	$t6, $t2, iend
	addiu	$t4, $t4, 1
	j	inner
iend:
	move	$a0, $t2
	li	$v0, 11
	syscall
	subu	$a0, $t4, $t0
	li	$v0, 1
	syscall
	move	$t0, $t4
	j	outer
fin:
	li	$v0, 11
	li	$a0, 10
	syscall
	li	$v0, 10
	syscall
