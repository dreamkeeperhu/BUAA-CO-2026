# L3 · 读 n 个数进数组，输出和 + 逆序
# 写完后：cd .. && python3 check.py L3

.data
a:      .space 400          # 100 个 int —— 单位是字节，所以是 400 不是 100
b:      .space 400          # b 紧跟在 a 后面：a 开小了就会踩进来

.text
main:
    # TODO: 读 n -> $s0；la $s1, a；la $s2, b

    # ---- 第一遍：读入 a ----
    # init: i = 0
read_loop:
    # test: i >= n 就 j read_done（记得 nop）
    # body: 读一个数，算地址 sll/addu，sw 存进去
    # step: i++
    # j read_loop
read_done:

    # ---- 求和 ----
sum_loop:
sum_done:

    # ---- b[i] = a[n-1-i] ----
rev_loop:
rev_done:

    # ---- 输出：sum 换行，然后 b 的 n 个数，中间空格（$a0=32），末尾换行 ----

    li   $v0, 10
    syscall
