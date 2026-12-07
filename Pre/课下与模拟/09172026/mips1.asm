.data
a: .space 400
Inva: .asciiz "Invalid"
.text
main:
	li $v0, 5
	syscall
	move $s0, $v0
	li $v0, 5
	syscall
	move $s1, $v0
	la $s2, a
	bgt $s0, 10, Invaild
	bgt $s1, 10, Invaild
	blt $s0, 1, Invaild
	blt $s1, 1, Invaild
	li $t0, 0
loopInputI:
	li $t1, 0
	bge $t0, $s0, endInputI
loopInputJ:
	bge $t1, $s1, endInputJ
	mul $t6, $t0, $s1
	addu $t7, $t6, $t1
	mul $t7, $t7, 4
	addu $t7, $t7, $s2
	li $v0, 5
	syscall
	sw $v0, 0($t7)
	addiu $t1, $t1, 1
	j loopInputJ
endInputJ:
	addiu $t0, $t0, 1
	j loopInputI
endInputI:
	# s4 = top s5 = bottom s6 = left s7 = right s3 = max t9 = last t8 = cur
	li $s4, 0
	addiu $s5, $s0, -1
	li $s6, 0
	addiu $s7, $s1, -1
	li $s3, 0
	lw $t9, 0($s2)
while:
	bgt $s4, $s5, end
	bgt $s6, $s7, end

	# 第一段：沿 top 行，列从 left 走到 right
	move $t0, $s4
	move $t1, $s6
loopRight:
	bgt $t1, $s7, endRight
	move $a1, $t0
	move $a2, $t1
	jal emit
	addiu $t1, $t1, 1
	j loopRight
endRight:
	addiu $s4, $s4, 1

	# 第二段：沿 right 列，行从 top 走到 bottom
	move $t0, $s4
	move $t1, $s7
loopDown:
	bgt $t0, $s5, endDown
	move $a1, $t0
	move $a2, $t1
	jal emit
	addiu $t0, $t0, 1
	j loopDown
endDown:
	addiu $s7, $s7, -1

	# 第三段：沿 bottom 行，列从 right 倒回 left
	bgt $s4, $s5, skipBottom
	move $t0, $s5
	move $t1, $s7
loopLeft:
	blt $t1, $s6, endLeft
	move $a1, $t0
	move $a2, $t1
	jal emit
	addiu $t1, $t1, -1
	j loopLeft
endLeft:
	addiu $s5, $s5, -1
skipBottom:

	# 第四段：沿 left 列，行从 bottom 倒回 top
	bgt $s6, $s7, skipUp
	move $t0, $s5
	move $t1, $s6
loopUp:
	blt $t0, $s4, endUp
	move $a1, $t0
	move $a2, $t1
	jal emit
	addiu $t0, $t0, -1
	j loopUp
endUp:
	addiu $s6, $s6, 1
skipUp:
	j while

end:
	move $a0, $s3
	li $v0, 1
	syscall
	li $v0, 11
	li $a0, 10
	syscall
	li $v0, 10
	syscall
Invaild:
	la $a0, Inva
	li $v0, 4
	syscall
	li $v0, 11
	li $a0, 10
	syscall
	li $v0, 10
	syscall

# emit: a1 = 行号, a2 = 列号
# 取出元素输出并换行，顺便更新 s3(max) 和 t9(last)
emit:
	mul $t6, $a1, $s1
	addu $t7, $t6, $a2
	mul $t7, $t7, 4
	addu $t7, $t7, $s2
	lw $t8, 0($t7)
	move $a0, $t8
	li $v0, 1
	syscall
	li $v0, 11
	li $a0, 10
	syscall
	subu $t6, $t8, $t9
	bge $t6, $zero, isAbs
	subu $t6, $zero, $t6
isAbs:
	ble $t6, $s3, noUpdate
	move $s3, $t6
noUpdate:
	move $t9, $t8
	jr $ra
