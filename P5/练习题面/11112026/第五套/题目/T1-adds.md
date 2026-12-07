# P5 · 11 月 11 日 · 第五套（晚上）

## 通用约定

- 在你自己的 P5 五级流水线 CPU（Verilog）上加本套三条指令，原有指令保留。有延迟槽，复位 PC 为 `0x3000`。
- 规格同官方 P5：顶层 `module mips(input clk, input reset)`，同步复位；IM 4096×32（`0x3000～0x6ffc`），DM 3072×32（`0x0000～0x2ffc`）。
- 输出格式同官方：写寄存器 `%d@%h: $%d <= %h`，写内存 `%d@%h: *%h <= %h`（最前面是 `$time`）。时间不比较；写 `$0` 的输出不比较；寄存器写、内存写各自按先后顺序比较。
- 测试程序只使用官方指令 `add, sub, ori, lw, sw, beq, lui, jal, jr, nop` 和本题新指令；延迟槽里不会出现跳转指令；访存地址字对齐，覆盖 `0x0000～0x2ffc`；程序会执行到 `0x6ffc`。
- 伪代码里 PC 指本条指令的地址，右侧的值都取执行前的旧值；没写到的寄存器、内存不改。`||` 表示拼接，左边为高位。分支 offset 为字偏移，与 beq 相同。
- 用 MARS 验证时挂上本套的 `.class` 插件，并打开延迟分支（Settings → Delayed branching，命令行加 `db`）。
- 每题 20 个测试点（每个测试程序约 4000 条指令），只显示 PASS / FAIL / TLE / ERROR。TLE：结果正确，但运行的周期数超过了限制。上传全部 `.v`，每道题单独测评。

## T1 · adds · 有符号饱和加

```asm
adds rd, rs, rt
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:11 | 10:6 | 5:0 |
|---|---|---|---|---|---|---|
| 内容 | 000000 | rs | rt | rd | 00000 | 111000 |

把 GPR[rs]、GPR[rt] 看作有符号数相加。结果大于 0x7fffffff 时写入 0x7fffffff；小于 -0x80000000 时写入 0x80000000；否则写入相加的结果。写入 GPR[rd]。

### 伪代码

```text
sum = GPR[rs] + GPR[rt]              (有符号，按无限精度算)
if sum > 0x7fffffff:        GPR[rd] = 0x7fffffff
else if sum < -0x80000000:  GPR[rd] = 0x80000000
else:                       GPR[rd] = sum[31:0]
PC = PC + 4
```

### 样例

| GPR[rs] | GPR[rt] | 写入 GPR[rd] |
|---|---|---|
| `0x7fffffff` | `0x00000001` | `0x7fffffff` |
| `0x80000000` | `0xffffffff` | `0x80000000` |
| `0x7fffffff` | `0xffffffff` | `0x7ffffffe` |
| `0x40000000` | `0x40000000` | `0x7fffffff` |
| `0xc0000000` | `0xc0000000` | `0x80000000` |
| `0xffffffff` | `0x00000001` | `0x00000000` |
