# L6 · 递归求 fib(n)，n ≤ 25
# 写完后：cd .. && python3 check.py L6
#
# 必须用 jal 递归调用自己。想清楚：跨过 jal 之后，哪些值还需要活着？

.text
main:
    # TODO: 读 n -> $a0，jal fib，打印 $v0 和换行
    li   $v0, 10
    syscall

# int fib(int n)   参数 $a0，返回值 $v0
fib:
    # ① 开帧：addiu $sp, $sp, -12
    # ② sw $ra / $s0 / $s1

    # if (n < 2) return n;
    #    slti $t0, $s0, 2
    #    beq  $t0, $zero, fib_rec   +  nop

    # fib(n-1) 的结果要留到 fib(n-2) 算完 —— 放哪个寄存器？

fib_rec:

fib_end:
    # ④ lw 恢复  ⑤ addiu $sp, $sp, 12  ⑥ jr $ra + nop
