# P1 状态机加练：凭证累计器

这是一道原创练习，针对逐字符输入、内部暂存和输出提交。不是历年原题，不包含参考实现。

## 统一约定

本题采用高电平异步复位。模块与 TB 接口已连接，TB 的样例由你手写；本地 run.py 只编译并运行你的 TB，不自动判断对错。网页上传 Receipt.v 可进行独立练习测评，语法错误显示编译器原文及行号。

## 文件与运行

- `题目.md`：完整题面。
- `Receipt.v`：只填功能逻辑。
- `Receipt_tb.v`：ISE 风格 TB，含时钟和复位，无预填测试输入。
- `python3 run.py`：本地运行自己手写的 TB，需要本机已有 iverilog / vvp。
- 完整目录另含 `启动网页.command`，可重新打开本机网页；下载的模块骨架包不包含网页服务。

ISE 中将 Receipt_tb 设为仿真顶层，运行 Behavioral Simulation，在波形或控制台观察输出。

命令行也可直接执行：

```sh
iverilog -g2005 -s Receipt_tb -o /tmp/receipt_test Receipt.v Receipt_tb.v
vvp /tmp/receipt_test
```

时钟周期为 20 ns，建议在下降沿改 char，上升沿后 #1 再打印。不要只运行 Receipt.v；测试输入写在 Receipt_tb.v 的 Add stimulus here 下方。
