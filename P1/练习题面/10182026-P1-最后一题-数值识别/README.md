# P1 最后一题：数值格式识别

这是原创加练，不是历年原题。先独立完成并自测，再上传一次最终测评。

## 统一约定

高电平异步复位，Moore 状态机，每个上升沿读取一个 ASCII 字符。完整要求见题目.md。不提供状态划分、转移图或参考实现。

## 文件与运行

- NumberChecker.v：空白功能模块。
- NumberChecker_tb.v：ISE 风格模板，接口、时钟、复位已搭好，样例由你手写。
- python3 run.py：使用本机已有 iverilog / vvp 编译运行自己的 TB，保留报错与打印，不自动判分。
- ISE：选择 NumberChecker_tb 为仿真顶层，运行 Behavioral Simulation。

网页所在完整目录另含启动网页.command；下载的模块工程包不包含网页服务。
