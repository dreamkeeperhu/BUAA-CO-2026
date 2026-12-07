# P5 · 11 月 17 日 · 第二套（仿 2024 第一套）

## 通用约定

- 在你自己的 P5 五级流水线 CPU（Verilog）上加本套三条指令，原有指令保留。有延迟槽，复位 PC 为 `0x3000`。
- 规格同官方 P5：顶层 `module mips(input clk, input reset)`，同步复位；IM 4096×32（`0x3000～0x6ffc`），DM 3072×32（`0x0000～0x2ffc`）。
- 输出格式同官方：写寄存器 `%d@%h: $%d <= %h`，写内存 `%d@%h: *%h <= %h`（最前面是 `$time`）。时间不比较；写 `$0` 的输出不比较；寄存器写、内存写各自按先后顺序比较。
- 测试程序只使用官方指令 `add, sub, ori, lw, sw, beq, lui, jal, jr, nop` 和本题新指令；延迟槽里不会出现跳转指令；程序会执行到 `0x6ffc`。lw/sw 的地址字对齐，新指令的地址要求见各题。
- 伪代码里 PC 指本条指令的地址，右侧的值都取执行前的旧值；没写到的寄存器、内存不改。`||` 表示拼接，左边为高位。分支 offset 为字偏移，与 beq 相同。
- 用 MARS 验证时挂上本套的 `.class` 插件，并打开延迟分支（Settings → Delayed branching，命令行加 `db`）。
- 每题 20 个测试点（每个测试程序约 4000 条指令），只显示 PASS / FAIL / TLE / ERROR。TLE：结果正确，但运行的周期数超过了限制。上传全部 `.v`，每道题单独测评。

## T3 · lwac · 两个字无符号相加，有进位写 $31，否则写 rt

```asm
lwac rt, offset(base)
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:0 |
|---|---|---|---|---|
| 内容 | 111011 | base | rt | offset |

addr = GPR[base] + sign_ext(offset)（字对齐）。这条指令要从 DM 读两个字：w0 = memory[addr]，w1 = memory[addr xor 4]（同一个 8 字节对齐块里的另一个字）。把 w0、w1 看作无符号数相加得到 t：t 超出 32 位无符号数的表示范围时，把 t 的低 32 位写入 GPR[31]；否则把 t 写入 GPR[rt]。

### 伪代码

```text
addr = GPR[base] + sign_ext(offset)
w0 = memory[addr]
w1 = memory[addr xor 0x4]
t = w0 + w1                              (无符号)
if t > 0xffffffff:
    GPR[31] = t[31:0]
else:
    GPR[rt] = t[31:0]
PC = PC + 4
```

### 样例

| 指令 | addr | w0 | w1（地址） | 写入 |
|---|---|---|---|---|
| `lwac $8, 0($9)` | `0x00000100` | `0x00000005` | `0x00000003`（`0x104`） | GPR[8] ← `0x00000008` |
| `lwac $8, 4($9)` | `0x00000104` | `0xfffffffe` | `0x00000003`（`0x100`） | GPR[31] ← `0x00000001` |
| `lwac $8, 0($9)` | `0x00000100` | `0x80000000` | `0x80000000`（`0x104`） | GPR[31] ← `0x00000000` |
| `lwac $8, 4($9)` | `0x00000104` | `0x7fffffff` | `0x7fffffff`（`0x100`） | GPR[8] ← `0xfffffffe` |
