# L5 · 2024 课上 T1：[m, n] 里最小的 a % b
# 写完后：cd .. && python3 check.py L5
#
# 提示：答案只可能是 0 或 m % b。想清楚为什么，再动手。
# 一定不要从 m 循环到 n —— 区间到一百万，必超时。

.text
main:
    # TODO: 读 b -> $s0, m -> $s1, n -> $s2

    # TODO: 算 m / b 的商和 n / b 的商
    #   div  $s1, $s0
    #   mflo $t0          # m / b
    #   mfhi $t2          # m % b   （余数顺手取出来，后面要用）
    #   div  $s2, $s0
    #   mflo $t1          # n / b

    # TODO: 商不相等 -> 答案 0；相等 -> 答案 m % b

    # TODO: 打印答案 + 换行

    li   $v0, 10
    syscall
