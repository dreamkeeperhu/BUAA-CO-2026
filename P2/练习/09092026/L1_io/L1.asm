# L1 · 读两个数，输出 a+b 和 a-b
# 写完后：cd .. && python3 check.py L1

.text
main:
    # TODO: 读第一个数，存进 $s0
    #   li $v0, 5
    #   syscall
    #   move $s0, $v0        <- 读完立刻搬走，别让服务号覆盖掉

    # TODO: 读第二个数，存进 $s1

    # TODO: 算 a+b 放进 $a0，li $v0,1 打印

    # TODO: 打印换行：li $a0,10  /  li $v0,11  /  syscall

    # TODO: 算 a-b 打印，再打一个换行

    # 结束程序（这两行别忘，否则 MARS 会往下跑到不存在的指令）
    li   $v0, 10
    syscall
