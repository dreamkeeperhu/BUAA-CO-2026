# L6 参考实现 —— 递归 fib
.text
main:
    li    $v0, 5
    syscall
    move  $a0, $v0
    jal   fib
    nop
    move  $a0, $v0
    li    $v0, 1
    syscall
    li    $a0, 10
    li    $v0, 11
    syscall
    li    $v0, 10
    syscall

# int fib(int n) —— 参数 $a0，返回 $v0
fib:
    addiu $sp, $sp, -12         # ① 开帧
    sw    $ra, 0($sp)           # ② $ra 会被下面的 jal 踩掉
    sw    $s0, 4($sp)           # ③ $s 是被调用者保存的，用之前先存
    sw    $s1, 8($sp)

    move  $s0, $a0              # n 要跨过两次 jal 活着，放 $s0

    slti  $t0, $s0, 2           # if (n < 2) return n;
    beq   $t0, $zero, fib_rec
    nop
    move  $v0, $s0
    j     fib_end
    nop

fib_rec:
    addiu $a0, $s0, -1
    jal   fib                   # fib(n-1)
    nop
    move  $s1, $v0              # 结果要跨过下一次 jal，放 $s1

    addiu $a0, $s0, -2
    jal   fib                   # fib(n-2)
    nop
    addu  $v0, $s1, $v0

fib_end:
    lw    $ra, 0($sp)           # ④ 恢复
    lw    $s0, 4($sp)
    lw    $s1, 8($sp)
    addiu $sp, $sp, 12          # ⑤ $sp 守恒
    jr    $ra
    nop
