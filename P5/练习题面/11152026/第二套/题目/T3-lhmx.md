# P5 · 11 月 15 日 · 第二套（上午）

## 通用约定

- 在你自己的 P5 五级流水线 CPU（Verilog）上加本套三条指令，原有指令保留。有延迟槽，复位 PC 为 `0x3000`。
- 规格同官方 P5：顶层 `module mips(input clk, input reset)`，同步复位；IM 4096×32（`0x3000～0x6ffc`），DM 3072×32（`0x0000～0x2ffc`）。
- 输出格式同官方：写寄存器 `%d@%h: $%d <= %h`，写内存 `%d@%h: *%h <= %h`（最前面是 `$time`）。时间不比较；写 `$0` 的输出不比较；寄存器写、内存写各自按先后顺序比较。
- 测试程序只使用官方指令 `add, sub, ori, lw, sw, beq, lui, jal, jr, nop` 和本题新指令；延迟槽里不会出现跳转指令；程序会执行到 `0x6ffc`。lw/sw 的地址字对齐，新指令的地址要求见各题。
- 伪代码里 PC 指本条指令的地址，右侧的值都取执行前的旧值；没写到的寄存器、内存不改。`||` 表示拼接，左边为高位。分支 offset 为字偏移，与 beq 相同。
- 用 MARS 验证时挂上本套的 `.class` 插件，并打开延迟分支（Settings → Delayed branching，命令行加 `db`）。
- 每题 20 个测试点（每个测试程序约 4000 条指令），只显示 PASS / FAIL / TLE / ERROR。TLE：结果正确，但运行的周期数超过了限制。上传全部 `.v`，每道题单独测评。

## T3 · lhmx · 读到的半字与同一字里另一个半字有符号比较，写 rt 或 base

```asm
lhmx rt, offset(base)
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:0 |
|---|---|---|---|---|
| 内容 | 110111 | base | rt | offset |

addr = GPR[base] + sign_ext(offset)，地址半字对齐（addr[0] = 0）。h0 = addr 处的半字（addr[1] = 0 时是那个字的低 16 位，= 1 时是高 16 位），h1 = 同一个字里的另一个半字。h0、h1 都看作 16 位有符号数：h0 ≥ h1 时把 sign_ext(h0) 写入 GPR[rt]；否则把 sign_ext(h1) 写入 GPR[base]。

### 伪代码

```text
addr = GPR[base] + sign_ext(offset)
word = memory[addr 所在的字]
h0 = addr[1] ? word[31:16] : word[15:0]
h1 = addr[1] ? word[15:0] : word[31:16]
if h0 >= h1:                             (有符号比较)
    GPR[rt] = sign_ext(h0)
else:
    GPR[base] = sign_ext(h1)
PC = PC + 4
```

### 样例

| addr | word | h0 | h1 | 写入 |
|---|---|---|---|---|
| `0x00000100` | `0x00030005` | `0x0005` | `0x0003` | GPR[rt] ← `0x00000005` |
| `0x00000102` | `0x00030005` | `0x0003` | `0x0005` | GPR[base] ← `0x00000005` |
| `0x00000100` | `0x80007fff` | `0x7fff` | `0x8000` | GPR[rt] ← `0x00007fff` |
| `0x00000102` | `0xfff0fff0` | `0xfff0` | `0xfff0` | GPR[rt] ← `0xfffffff0` |
