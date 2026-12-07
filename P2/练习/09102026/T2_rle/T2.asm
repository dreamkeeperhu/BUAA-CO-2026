# T2 · 游程编码
# 输入：一行小写字母
# 输出：a3b2c1 这样的压缩结果，一行

.data
# TODO: 一个读字符串用的缓冲区

.text
main:
	# TODO: syscall 8 读一整行

	# TODO: 外层循环 —— 结束条件有两个：'\0'(0) 和 '\n'(10)
	#   内层循环数出这一段有多少个相同字符
	#   syscall 11 打字符，syscall 1 打个数
	#   取字符用 lb，下标就是字节偏移，不要乘 4

	# TODO: 末尾补一个换行

	li	$v0, 10
	syscall
