.data
a: .space 400
vis: .space 400
dx: .space 100
dy: .space 100
.text
main:
	# input n m
	li $v0, 5
	syscall
	move $s0, $v0    # s0 = n
	li $v0, 5
	syscall
	move $s1, $v0   # s1 = m
	li $s6, 0
	
	#initialize dx dy
	la $t6, dx
	li $t7, -1
	sw $t7, 0($t6)
	li $t7, 1
	sw $t7, 4($t6)
	li $t7, 0
	sw $t7, 8($t6)
	li $t7, 0
	sw $t7, 12($t6)
	
	la $t6, dy
	li $t7, 0
	sw $t7, 0($t6)
	li $t7, 0
	sw $t7, 4($t6)
	li $t7, -1
	sw $t7, 8($t6)
	li $t7, 1
	sw $t7, 12($t6)
	
	#input a[i][j]
	li $t0, 0
	mul $t1, $s0, $s1  
loopInput:
	bge $t0, $t1, endInput  # 0 - m*n-1
	mul $t6, $t0, 4
	la $t7, a
	addu $t6, $t6, $t7
	li $v0, 5
	syscall
	sw $v0, 0($t6)
	addiu $t0, $t0, 1
	j loopInput
	
endInput:
	
	#input sx, sy, ex, ey
	li $v0, 5
	syscall
	move $s2, $v0   # s2 = sx
	li $v0, 5
	syscall
	move $s3, $v0   # s3 = sy
	li $v0, 5
	syscall
	move $s4, $v0   # s4 = ex
	li $v0, 5
	syscall
	move $s5, $v0   # s5 = ey
	addiu $s2, $s2, -1
	addiu $s3, $s3, -1
	addiu $s4, $s4, -1
	addiu $s5, $s5, -1
	
	#load a[sx][sy]
	mul $t6, $s2, $s1
	addu $t6, $t6, $s3
	mul $t6, $t6, 4
	la $t7, a
	addu $t6, $t6, $t7
	lw $t7, 0($t6)
	bne $t7, 0, NotZero
	
	#load a[ex][ey]
	mul $t6, $s4, $s1
	addu $t6, $t6, $s5
	mul $t6, $t6, 4
	la $t7, a
	addu $t6, $t6, $t7
	lw $t7, 0($t6)
	bne $t7, 0, NotZero
	
	#dfs(sx,sy)
	move $a0, $s2
	move $a1, $s3
	jal dfs
	
NotZero:
	move $a0, $s6   # s6 = ans
	li $v0, 1
	syscall
	li $v0, 10 
	syscall
	
#dfs
dfs:
	# x==ex && y ==ey
	# a0 = x , a1 = y
	bne $a0, $s4, notEq
	bne $a1, $s5, notEq
	addiu $s6, $s6, 1
	jr $ra

notEq:
	#vis[x][y] = 1
	mul $t6, $a0, $s1
	addu $t6, $t6, $a1
	mul $t6, $t6, 4
	la $t7, vis
	addu $t6, $t6, $t7
	li $t7, 1
	sw $t7, 0($t6)
	
	# for (i=0;i<4;i++)
	li $t0, 0
loopI:
	bge $t0, 4, endI
	#calc nx
	#t8 = nx
	mul $t6, $t0, 4
	la $t7, dx
	addu $t6, $t6, $t7
	lw $t8, 0($t6) 
	addu $t8, $t8, $a0  # x + dx
	
	#calc nx
	#t9 = ny
	mul $t6, $t0, 4
	la $t7, dy
	addu $t6, $t6, $t7
	lw $t9, 0($t6)   
	addu $t9, $t9, $a1  # y + dy
	
	# 1:
	blt $t8, 0, notAv
	bge $t8, $s0, notAv
	
	# 2:
	blt $t9, 0, notAv
	bge $t9, $s1, notAv
	
	# 3:
	# load a[nx][ny]
	mul $t6, $t8, $s1
	addu $t6, $t6, $t9
	mul $t6, $t6, 4
	la $t7, a
	addu $t6, $t6, $t7
	lw $t7, 0($t6)
	# judge
	beq $t7, 1, notAv
	
	# 4:
	#load b[nx][ny]
	mul $t6, $t8, $s1
	addu $t6, $t6, $t9
	mul $t6, $t6, 4
	la $t7, vis
	addu $t6, $t6, $t7
	lw $t7, 0($t6)
	# judge
	beq $t7, 1, notAv
	
	# store sp
	# x, y, i, ra
	addiu $sp, $sp, -16
	sw $a0, 0($sp)
	sw $a1, 4($sp)
	sw $t0, 8($sp)
	sw $ra, 12($sp)
	
	# dfs
	move $a0, $t8
	move $a1, $t9
	jal dfs
	
	# restore sp
	lw $a0, 0($sp)
	lw $a1, 4($sp)
	lw $t0, 8($sp)
	lw $ra, 12($sp)
	addiu $sp, $sp, 16
	addiu $t0, $t0, 1
	j loopI
	
notAv:
	addiu $t0, $t0, 1
	j loopI

endI:
	#vis[x][y] = 0
	mul $t6, $a0, $s1
	addu $t6, $t6, $a1
	mul $t6, $t6, 4
	la $t7, vis
	addu $t6, $t6, $t7
	li $t7, 0
	sw $t7, 0($t6)
	jr $ra
	
