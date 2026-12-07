# L5 参考实现 —— 2024 课上 T1
.text
main:
    li    $v0, 5
    syscall
    move  $s0, $v0              # b
    li    $v0, 5
    syscall
    move  $s1, $v0              # m
    li    $v0, 5
    syscall
    move  $s2, $v0              # n

    div   $s1, $s0              # m ÷ b
    mflo  $t0                   # m / b
    mfhi  $t2                   # m % b
    div   $s2, $s0              # n ÷ b
    mflo  $t1                   # n / b

    beq   $t0, $t1, same_block  # 同一块内：答案是 m % b
    nop
    li    $a0, 0                # 跨块：区间里有 b 的倍数
    j     print
    nop
same_block:
    move  $a0, $t2
print:
    li    $v0, 1
    syscall
    li    $a0, 10
    li    $v0, 11
    syscall

    li    $v0, 10
    syscall
