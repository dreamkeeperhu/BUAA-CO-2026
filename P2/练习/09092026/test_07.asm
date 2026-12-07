.data
a: .word 8
b: .word 12
c: .word 0
.text
main:
	la $t5,a
	la $t6,b
	lw $t1,0($t5)
	lw $t2,0($t6)
	blt $t1,$t2,less
	subu $t3,$t1,$t2
		
	j end	
less: 
	
	addu $t3,$t1,$t2
end:
	la $t4, c
	sw $t3, 0($t4)