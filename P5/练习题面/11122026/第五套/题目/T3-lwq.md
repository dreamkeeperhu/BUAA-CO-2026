# P5 · 11 月 12 日 · 第五套（晚上）

## 通用约定

- 在你自己的 P5 五级流水线 CPU（Verilog）上加本套三条指令，原有指令保留。有延迟槽，复位 PC 为 `0x3000`。
- 规格同官方 P5：顶层 `module mips(input clk, input reset)`，同步复位；IM 4096×32（`0x3000～0x6ffc`），DM 3072×32（`0x0000～0x2ffc`）。
- 输出格式同官方：写寄存器 `%d@%h: $%d <= %h`，写内存 `%d@%h: *%h <= %h`（最前面是 `$time`）。时间不比较；写 `$0` 的输出不比较；寄存器写、内存写各自按先后顺序比较。
- 测试程序只使用官方指令 `add, sub, ori, lw, sw, beq, lui, jal, jr, nop` 和本题新指令；延迟槽里不会出现跳转指令；访存地址字对齐，覆盖 `0x0000～0x2ffc`；程序会执行到 `0x6ffc`。
- 伪代码里 PC 指本条指令的地址，右侧的值都取执行前的旧值；没写到的寄存器、内存不改。`||` 表示拼接，左边为高位。分支 offset 为字偏移，与 beq 相同。
- 用 MARS 验证时挂上本套的 `.class` 插件，并打开延迟分支（Settings → Delayed branching，命令行加 `db`）。
- 每题 20 个测试点（每个测试程序约 4000 条指令），只显示 PASS / FAIL / TLE / ERROR。TLE：结果正确，但运行的周期数超过了限制。上传全部 `.v`，每道题单独测评。

## T3 · lwq · 读出的低 2 位四选一：rt / base / $31 / 不写

```asm
lwq rt, offset(base)
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:0 |
|---|---|---|---|---|
| 内容 | 111011 | base | rt | offset |

从 GPR[base] + sign_ext(offset) 读出一个字 word，按 word 的低 2 位决定写到哪里：00 写 GPR[rt]；01 写 GPR[base]（base 就是 rs 字段指定的寄存器）；10 写 GPR[31]；11 不写任何寄存器。写入的值都是 word。

### 伪代码

```text
addr = GPR[base] + sign_ext(offset)
word = memory[addr]
case word[1:0]:
    00: GPR[rt]   = word
    01: GPR[base] = word
    10: GPR[31]   = word
    11: 不写
PC = PC + 4
```

### 样例

| 指令 | 读出的 word | 写入 |
|---|---|---|
| `lwq $8, 0($9)` | `0x00000120` | GPR[8] ← `0x00000120` |
| `lwq $8, 0($9)` | `0x00000121` | GPR[9] ← `0x00000121` |
| `lwq $8, 0($9)` | `0x00000122` | GPR[31] ← `0x00000122` |
| `lwq $8, 0($9)` | `0x00000123` | 不写 |
