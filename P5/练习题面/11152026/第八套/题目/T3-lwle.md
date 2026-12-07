# P5 · 11 月 15 日 · 第八套（晚上）

## 通用约定

- 在你自己的 P5 五级流水线 CPU（Verilog）上加本套三条指令，原有指令保留。有延迟槽，复位 PC 为 `0x3000`。
- 规格同官方 P5：顶层 `module mips(input clk, input reset)`，同步复位；IM 4096×32（`0x3000～0x6ffc`），DM 3072×32（`0x0000～0x2ffc`）。
- 输出格式同官方：写寄存器 `%d@%h: $%d <= %h`，写内存 `%d@%h: *%h <= %h`（最前面是 `$time`）。时间不比较；写 `$0` 的输出不比较；寄存器写、内存写各自按先后顺序比较。
- 测试程序只使用官方指令 `add, sub, ori, lw, sw, beq, lui, jal, jr, nop` 和本题新指令；延迟槽里不会出现跳转指令；程序会执行到 `0x6ffc`。lw/sw 的地址字对齐，新指令的地址要求见各题。
- 伪代码里 PC 指本条指令的地址，右侧的值都取执行前的旧值；没写到的寄存器、内存不改。`||` 表示拼接，左边为高位。分支 offset 为字偏移，与 beq 相同。
- 用 MARS 验证时挂上本套的 `.class` 插件，并打开延迟分支（Settings → Delayed branching，命令行加 `db`）。
- 每题 20 个测试点（每个测试程序约 4000 条指令），只显示 PASS / FAIL / TLE / ERROR。TLE：结果正确，但运行的周期数超过了限制。上传全部 `.v`，每道题单独测评。

## T3 · lwle · word 低 5 位不超过 rt 就写到该号，否则写 $31

```asm
lwle rt, offset(base)
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:0 |
|---|---|---|---|---|
| 内容 | 110101 | base | rt | offset |

从 GPR[base] + sign_ext(offset) 读出一个字 word（地址字对齐）。k = word[4:0]（无符号）。把指令的 rt 字段看作无符号数：k ≤ rt 时把 word ^ GPR[rt] 写入 GPR[k]；否则把 word ^ GPR[rt] 写入 GPR[31]。

### 伪代码

```text
addr = GPR[base] + sign_ext(offset)
word = memory[addr]
k = word[4:0]
if k <= rt:
    GPR[k] = word ^ GPR[rt]
else:
    GPR[31] = word ^ GPR[rt]
PC = PC + 4
```

### 样例

| 读出的 word | GPR[rt] | k | 写入（rt 字段 = 12） |
|---|---|---|---|
| `0x0000000c` | `0x0000ffff` | 12 | GPR[12] ← `0x0000fff3` |
| `0x0000000d` | `0x0000ffff` | 13 | GPR[31] ← `0x0000fff2` |
| `0xabcdef05` | `0x0000ffff` | 5 | GPR[5] ← `0xabcd10fa` |
| `0x0000001f` | `0x0000ffff` | 31 | GPR[31] ← `0x0000ffe0` |
