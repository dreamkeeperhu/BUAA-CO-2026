.macro push(%d)
	addi $sp, $sp, -4
	sw %d, 0($sp)
.end_macro

.macro pop(%d)
	lw %d, 0($sp)
	addi $sp, $sp, 4
.end_macro

li $s0, 14
li $s1, 21
move $a0, $s0
move $a1, $s0
jal gcd
move $v0, $ra
li $v0, 1
syscall

gcd:
push($ra)
beq $a1, $0, zero
div $a0, $a1
move $a0, $a1
mfhi $a1
jal gcd
pop($ra)
jr $ra


zero:
move $v0, $a0
pop($ra)
jr $ra