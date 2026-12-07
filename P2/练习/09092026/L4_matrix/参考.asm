# L4 参考实现 —— 转置
.data
mat:    .space 1600             # 20 * 20 * 4

.text
main:
    li    $v0, 5
    syscall
    move  $s0, $v0              # n 行
    li    $v0, 5
    syscall
    move  $s1, $v0              # m 列
    la    $s2, mat

    li    $t0, 0                # i
read_i:
    bge   $t0, $s0, read_done
    nop
    li    $t1, 0                # j
read_j:
    bge   $t1, $s1, read_i_next
    nop
    li    $v0, 5
    syscall
    mul   $t4, $t0, $s1         # i * m
    addu  $t4, $t4, $t1         # + j
    sll   $t4, $t4, 2           # * 4
    addu  $t4, $s2, $t4         # &a[i][j]
    sw    $v0, 0($t4)
    addiu $t1, $t1, 1
    j     read_j
    nop
read_i_next:
    addiu $t0, $t0, 1
    j     read_i
    nop
read_done:

    li    $t1, 0                # j 走列，作为输出的行号
out_j:
    bge   $t1, $s1, out_done
    nop
    li    $t0, 0                # i 走行
out_i:
    bge   $t0, $s0, out_j_next
    nop
    mul   $t4, $t0, $s1
    addu  $t4, $t4, $t1
    sll   $t4, $t4, 2
    addu  $t4, $s2, $t4
    lw    $a0, 0($t4)
    li    $v0, 1
    syscall
    addiu $t5, $s0, -1          # n - 1
    bge   $t0, $t5, no_space    # if (i < n-1) 取反跳过
    nop
    li    $a0, 32               # ' '
    li    $v0, 11
    syscall
no_space:
    addiu $t0, $t0, 1
    j     out_i
    nop
out_j_next:
    li    $a0, 10               # '\n'
    li    $v0, 11
    syscall
    addiu $t1, $t1, 1
    j     out_j
    nop
out_done:
    li    $v0, 10
    syscall
