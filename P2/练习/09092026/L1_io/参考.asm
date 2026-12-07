# L1 参考实现
.text
main:
    li    $v0, 5
    syscall
    move  $s0, $v0          # a：读完立刻搬走
    li    $v0, 5
    syscall
    move  $s1, $v0          # b

    addu  $a0, $s0, $s1     # a + b
    li    $v0, 1
    syscall
    li    $a0, 10           # '\n'
    li    $v0, 11
    syscall

    subu  $a0, $s0, $s1     # a - b
    li    $v0, 1
    syscall
    li    $a0, 10
    li    $v0, 11
    syscall

    li    $v0, 10
    syscall
