# T3 · 分解求和
# 输入：n（2 ≤ n ≤ 12）
# 输出：每行一种非递减拆法，形如 1+1+2，字典序

.data
# TODO: 存当前拆法的数组

.text
main:
	# TODO: 读 n，调用 dfs(0, n, 1)

	li	$v0, 10
	syscall

# ---------------------------------------------------------------
# dfs($a0 = idx, $a1 = rest, $a2 = minv)
dfs:
	# TODO: 开栈帧，保存 $ra 和你要用的 $s
	#   idx / rest / minv / v 这四个都要活过 jal，只能放 $s

	# TODO: rest == 0 时，idx >= 2 就调 printseq(idx)，然后返回

	# TODO: for v = minv; v <= rest; v++
	#         a[idx] = v
	#         dfs(idx+1, rest-v, v)

	# TODO: 恢复现场，jr $ra
	jr	$ra

# ---------------------------------------------------------------
# printseq($a0 = len)   叶函数，不用存 $ra
printseq:
	# TODO: 先把 $a0 挪走，因为打印字符时要用 $a0
	# TODO: k = 0..len-1，k != 0 时先打一个 '+'(43)，再打 a[k]
	# TODO: 末尾打一个 '\n'(10)
	jr	$ra
