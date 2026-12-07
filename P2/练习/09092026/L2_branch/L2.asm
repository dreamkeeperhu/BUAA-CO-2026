# L2 · 三个数的最大值和它的编号
# 写完后：cd .. && python3 check.py L2

.text
main:
    # TODO: 读 a -> $t0, b -> $t1, c -> $t2

    # mx = a, id = 1
    # TODO: move $t3, $t0   /   li $t4, 1

    # if (b > mx) { mx = b; id = 2; }
    # TODO: 条件取反跳过 —— ble $t1, $t3, skip_b  +  nop
skip_b:

    # if (c > mx) { mx = c; id = 3; }
skip_c:

    # TODO: 打印 mx、换行、id、换行

    li   $v0, 10
    syscall
