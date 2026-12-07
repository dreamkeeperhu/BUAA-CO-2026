# 课下指令回归：add sub addu subu ori lui lw sw beq jal jr nop
    ori  $1, $0, 0x1234
    lui  $2, 0xffff
    ori  $2, $2, 0xfff0
    lui  $3, 0x8000
    addu $4, $1, $2
    add  $5, $2, $2
    subu $6, $1, $2
    sub  $7, $0, $1
    add  $8, $3, $1      # 课程版 MARS 的 add 溢出会报异常，这里取不溢出的数（负 + 正）
    ori  $0, $0, 0x00ff
    addu $0, $1, $1
    ori  $9, $0, 0x0010
    sw   $1, 0($0)
    sw   $2, 4($9)
    sw   $4, -4($9)
    lw   $10, 0($0)
    lw   $11, -12($9)
    lw   $12, 20($0)
    nop
    beq  $10, $1, b1
    ori  $13, $0, 1
b1: beq  $10, $2, b2
    ori  $14, $0, 2
b2: ori  $15, $0, 3
    ori  $16, $0, 0
    ori  $17, $0, 4
    ori  $18, $0, 1
loop:
    addu $16, $16, $18
    sw   $16, 32($0)
    beq  $16, $17, out
    beq  $0, $0, loop
out:
    jal  func
    addu $19, $31, $0
    beq  $0, $0, end
func:
    lw   $20, 32($0)
    addu $21, $31, $0
    jr   $31
end:
    jal  nxt
nxt:
    addu $22, $31, $0
    lui  $23, 0x1234
    sw   $23, 12($0)
