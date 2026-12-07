.text
main:
    li $v0, 5
    syscall
    move $s0, $v0

    # n % 4
    li $t0, 4
    div $s0, $t0
    mfhi $t7
    bne $t7, $zero, notRun

    # n % 100
    li $t0, 100
    div $s0, $t0
    mfhi $t7
    bne $t7, $zero, Run

    # n % 400
    li $t0, 400
    div $s0, $t0
    mfhi $t7
    bne $t7, $zero, notRun

    j Run

notRun:
    li $a0, 0
    li $v0, 1
    syscall

    li $v0, 10
    syscall

Run:
    li $a0, 1
    li $v0, 1
    syscall

    li $v0, 10
    syscall