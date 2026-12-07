.data
cost: .space 200
gain: .space 200
head: .space 200
to: .space 200
nextEdge: .space 200
dp: .space 4000

.macro read(%dst)
	li $v0, 5
	syscall
	move %dst, $v0
.end_macro 

.macro put(%src)
	li $v0, 1
	move $a0, %src
	syscall
.end_macro 

.macro getArr(%dst, %arr, %idx)
	mul $t8, %idx, 4
	la $t9, %arr
	addu $t8, $t8, $t9
	lw %dst, 0($t8)
.end_macro 

.macro setArr(%src, %arr, %idx)
	mul $t8, %idx, 4
	la $t9, %arr
	addu $t8, $t8, $t9
	sw %src, 0($t8)
.end_macro 

.macro saveSp(%src)
	addiu $sp, $sp, -4
	sw %src, 0($sp)
.end_macro 

.macro loadSp(%dst)
	lw %dst, 0($sp)
	addiu $sp, $sp, 4
.end_macro 

.macro addEdge(%u, %v)
	setArr(%v, to, $s2)
	getArr($t7, head, %u)
	setArr($t7, nextEdge, $s2)
	setArr($s2, head, %u)
	addiu $s2, $s2, 1
.end_macro 

.macro get(%dst, %arr, %i, %j)
	mul $t8, %i, 22
	addu $t8, $t8, %j
	mul $t8, $t8, 4
	la $t9, %arr
	addu $t8, $t8, $t9
	lw %dst, 0($t8)
.end_macro 

.macro set(%src, %arr, %i, %j)
	mul $t8, %i, 22
	addu $t8, $t8, %j
	mul $t8, $t8, 4
	la $t9, %arr
	addu $t8, $t8, $t9
	sw %src, 0($t8)
.end_macro 

.text
main:
	read($s0)
	
	li $t0, 1
loopInit:
	bgt $t0, $s0, endInit
	
	li $t6, -1
	setArr($t6, head, $t0)
	
	read($t6)
	setArr($t6, cost, $t0)
	
	read($t6)
	setArr($t6, gain, $t0)
	addiu $t0, $t0, 1
	j loopInit
endInit:
	
	li $t1, 2
loopAddEdge:
	bgt $t1, $s0, endAddEdge
	
	read($t6)
	addEdge($t6, $t1)
	addiu $t1, $t1, 1
	j loopAddEdge
endAddEdge:
	
	read($s1)
	
	li $t0, 0
loopQ:
	bge $t0, $s1, endLoopQ
	
	read($a0)
	read($a1)
	
	saveSp($t0)
	jal solve
	loadSp($t0)
	
	put($a2)
	li $v0, 11
	li $a0, 10
	syscall
	
	addiu $t0, $t0, 1
	j loopQ
endLoopQ:

	li $v0, 10
	syscall

solve:
	saveSp($ra)
	jal dfs
	loadSp($ra)
	li $a2, 0
	
	li $t0, 0
loopB:
	bgt $t0, $a1, endloopB
	get($t6, dp, $a0, $t0)
	bgt $t6, $a2, updateAns
	addiu $t0, $t0, 1
	j loopB

updateAns:
	move $a2, $t6
	addiu $t0, $t0, 1
	j loopB
	
endloopB:
	jr $ra

dfs:
	li $t0, 0
loop1:
	bgt $t0, $a1, end1
	li $t6, -1
	set($t6, dp, $a0, $t0)
	addiu $t0, $t0, 1
	j loop1
end1:	
	
	getArr($t6, cost, $a0)
	bgt $t6, $a1, notDP1
	getArr($t7, gain, $a0)
	set($t7, dp, $a0, $t6)
	
notDP1:

	getArr($t1, head, $a0)
loop2:
	beq $t1, -1, end2
	getArr($t2, to, $t1)
	
	saveSp($a0)
	saveSp($a1)
	saveSp($t1)
	saveSp($t2)
	saveSp($ra)
	move $a0, $t2
	jal dfs
	loadSp($ra)
	loadSp($t2)
	loadSp($t1)
	loadSp($a1)
	loadSp($a0)
	
	move $t0, $a1
	getArr($t4, cost, $a0)
loop3:
    blt $t0, $t4, end3

    li $t3, 1
loop4:
    subu $t6, $t0, $t4
    bgt $t3, $t6, end4

    # dp[u][b - take]
    subu $t6, $t0, $t3
    get($t6, dp, $a0, $t6)
    beq $t6, -1, nextTake

    # dp[v][take]
    get($t7, dp, $t2, $t3)
    beq $t7, -1, nextTake

    # candidate = dp[u][b-take] + dp[v][take]
    addu $t6, $t6, $t7

    # dp[u][b]
    get($t7, dp, $a0, $t0)

    # if candidate > dp[u][b]
    ble $t6, $t7, nextTake
    set($t6, dp, $a0, $t0)

nextTake:
    addiu $t3, $t3, 1
    j loop4

end4:
    addiu $t0, $t0, -1
    j loop3

end3:
	getArr($t1, nextEdge, $t1)
	j loop2
	
end2:
	jr $ra	
	
# s0 = n , s1 = q , s2 = edgeCnt , t0 = i , t1 = v , a0 = root , a1 = budget , a2 = ans
# a0 = u , a1 = limit , t0 = b , t1 = e , t2 = v , t3 = take , t4 = cost[u]




