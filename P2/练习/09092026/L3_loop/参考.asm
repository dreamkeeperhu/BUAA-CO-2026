# L3 参考实现
.data
a:      .space 400              # 100 * 4 字节
b:      .space 400

.text
main:
    li    $v0, 5
    syscall
    move  $s0, $v0              # n
    la    $s1, a
    la    $s2, b

    li    $t0, 0                # i = 0
read_loop:
    bge   $t0, $s0, read_done   # i < n 不成立就退出
    nop
    li    $v0, 5
    syscall
    sll   $t1, $t0, 2           # i * 4
    addu  $t2, $s1, $t1         # &a[i]
    sw    $v0, 0($t2)
    addiu $t0, $t0, 1           # step
    j     read_loop
    nop
read_done:

    li    $s3, 0                # sum = 0
    li    $t0, 0
sum_loop:
    bge   $t0, $s0, sum_done
    nop
    sll   $t1, $t0, 2
    addu  $t2, $s1, $t1
    lw    $t3, 0($t2)
    addu  $s3, $s3, $t3
    addiu $t0, $t0, 1
    j     sum_loop
    nop
sum_done:

    li    $t0, 0                # b[i] = a[n-1-i]
rev_loop:
    bge   $t0, $s0, rev_done
    nop
    subu  $t4, $s0, $t0
    addiu $t4, $t4, -1          # n-1-i
    sll   $t4, $t4, 2
    addu  $t4, $s1, $t4
    lw    $t3, 0($t4)
    sll   $t1, $t0, 2
    addu  $t2, $s2, $t1         # &b[i]
    sw    $t3, 0($t2)
    addiu $t0, $t0, 1
    j     rev_loop
    nop
rev_done:

    move  $a0, $s3              # 打印 sum
    li    $v0, 1
    syscall
    li    $a0, 10
    li    $v0, 11
    syscall

    li    $t0, 0
out_loop:
    bge   $t0, $s0, out_done
    nop
    sll   $t1, $t0, 2
    addu  $t2, $s2, $t1
    lw    $a0, 0($t2)
    li    $v0, 1
    syscall
    addiu $t5, $s0, -1
    bge   $t0, $t5, no_space    # if (i < n-1) 取反跳过
    nop
    li    $a0, 32               # ' '
    li    $v0, 11
    syscall
no_space:
    addiu $t0, $t0, 1
    j     out_loop
    nop
out_done:
    li    $a0, 10
    li    $v0, 11
    syscall
    li    $v0, 10
    syscall
