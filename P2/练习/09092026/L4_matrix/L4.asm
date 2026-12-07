# L4 · 矩阵转置
# 写完后：cd .. && python3 check.py L4

.data
mat:    .space 1600         # 20 * 20 * 4 字节

.text
main:
    # TODO: 读 n -> $s0, m -> $s1；la $s2, mat

    # ---- 读入：i 外层 0..n-1，j 内层 0..m-1 ----
    # 地址 = $s2 + ((i * m + j) << 2)
    #   mul  $t4, $t0, $s1     # i * m      （或者 sll/addu 手动凑）
    #   addu $t4, $t4, $t1     # + j
    #   sll  $t4, $t4, 2       # * 4
    #   addu $t4, $s2, $t4

    # ---- 输出：j 外层 0..m-1，i 内层 0..n-1 ----
    # 打印 a[i][j]；若 i < n-1 再打一个空格（$a0 = 32）
    # 内层跑完打一个换行（$a0 = 10）

    li   $v0, 10
    syscall
