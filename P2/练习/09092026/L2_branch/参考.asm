# L2 参考实现 —— 分支一律「条件取反 + 跳过」，分支后留 nop
.text
main:
    li    $v0, 5
    syscall
    move  $t0, $v0          # a
    li    $v0, 5
    syscall
    move  $t1, $v0          # b
    li    $v0, 5
    syscall
    move  $t2, $v0          # c

    move  $t3, $t0          # mx = a
    li    $t4, 1            # id = 1

    ble   $t1, $t3, skip_b  # C 里是 if (b > mx)，这里写 <= 跳过
    nop
    move  $t3, $t1
    li    $t4, 2
skip_b:
    ble   $t2, $t3, skip_c
    nop
    move  $t3, $t2
    li    $t4, 3
skip_c:

    move  $a0, $t3
    li    $v0, 1
    syscall
    li    $a0, 10
    li    $v0, 11
    syscall

    move  $a0, $t4
    li    $v0, 1
    syscall
    li    $a0, 10
    li    $v0, 11
    syscall

    li    $v0, 10
    syscall
