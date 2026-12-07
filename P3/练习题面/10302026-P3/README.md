# P3 · 10 月 30 日三题

[查看本套题面](题目/)

- T1：subusat，无符号饱和减法，opcode=0x00、funct=0x30。
- T2：bctz，末尾零计数比较分支，opcode=0x3a。
- T3：lhx，双寄存器寻址有符号半字加载，opcode=0x00、funct=0x31。

完整题面见 `题面.md`，分题题面见 `题目/`。

上传自己的 CPU.circ，三题分别测评，每题 6 组，仅显示 PASS / FAIL / ERROR。
接口沿用现有 P3 测评（Logisim 2.7.1，main 的 reset 与八个输出口不变）。

验证：18 组测试的 MARS 扩展执行记录与独立 Python 模型一致；参考 Logisim 电路 18/18；五种错误变异电路均被拒绝。验证脚本和结果保存在 `.judge/`。
