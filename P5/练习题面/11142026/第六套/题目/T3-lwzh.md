# P5 · 11 月 14 日 · 第六套（细节专项）

## 通用约定

- 在你自己的 P5 五级流水线 CPU（Verilog）上加本套三条指令，原有指令保留。有延迟槽，复位 PC 为 `0x3000`。
- 规格同官方 P5：顶层 `module mips(input clk, input reset)`，同步复位；IM 4096×32（`0x3000～0x6ffc`），DM 3072×32（`0x0000～0x2ffc`）。
- 输出格式同官方：写寄存器 `%d@%h: $%d <= %h`，写内存 `%d@%h: *%h <= %h`（最前面是 `$time`）。时间不比较；写 `$0` 的输出不比较；寄存器写、内存写各自按先后顺序比较。
- 测试程序只使用官方指令 `add, sub, ori, lw, sw, beq, lui, jal, jr, nop` 和本题新指令；延迟槽里不会出现跳转指令；程序会执行到 `0x6ffc`。lw/sw 的地址字对齐，新指令的地址要求见各题。
- 伪代码里 PC 指本条指令的地址，右侧的值都取执行前的旧值；没写到的寄存器、内存不改。`||` 表示拼接，左边为高位。分支 offset 为字偏移，与 beq 相同。
- 用 MARS 验证时挂上本套的 `.class` 插件，并打开延迟分支（Settings → Delayed branching，命令行加 `db`）。
- 每题 20 个测试点（每个测试程序约 4000 条指令），只显示 PASS / FAIL / TLE / ERROR。TLE：结果正确，但运行的周期数超过了限制。上传全部 `.v`，每道题单独测评。

## T3 · lwzh · 高半字 0 的个数作目的编号，写 GPR[rt] 减去互换后的字

```asm
lwzh rt, offset(base)
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:0 |
|---|---|---|---|---|
| 内容 | 110011 | base | rt | offset |

从 GPR[base] + sign_ext(offset) 读出一个字 word（地址字对齐）。n = word 高 16 位中 0 的个数。把 word 的高、低两个半字互换得到 x，把 GPR[rt] − x 写入编号为 n 的寄存器。

### 伪代码

```text
addr = GPR[base] + sign_ext(offset)
word = memory[addr]
n = word[31:16] 中 0 的个数
x = word[15:0] || word[31:16]
GPR[n] = GPR[rt] - x
PC = PC + 4
```

### 样例

| 读出的 word | GPR[rt] | n | 写入 |
|---|---|---|---|
| `0x0f0f1234` | `0x00000000` | 8 | GPR[8] ← `0xedcbf0f1` |
| `0xfffe0001` | `0x00010000` | 1 | GPR[1] ← `0xffff0002` |
| `0x7fff8000` | `0x00010000` | 1 | GPR[1] ← `0x80008001` |
| `0xffff5678` | `0x11111111` | 0 | 不写（$0） |
