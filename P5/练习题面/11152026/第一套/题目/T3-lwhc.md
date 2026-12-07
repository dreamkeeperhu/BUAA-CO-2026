# P5 · 11 月 15 日 · 第一套（上午）

## 通用约定

- 在你自己的 P5 五级流水线 CPU（Verilog）上加本套三条指令，原有指令保留。有延迟槽，复位 PC 为 `0x3000`。
- 规格同官方 P5：顶层 `module mips(input clk, input reset)`，同步复位；IM 4096×32（`0x3000～0x6ffc`），DM 3072×32（`0x0000～0x2ffc`）。
- 输出格式同官方：写寄存器 `%d@%h: $%d <= %h`，写内存 `%d@%h: *%h <= %h`（最前面是 `$time`）。时间不比较；写 `$0` 的输出不比较；寄存器写、内存写各自按先后顺序比较。
- 测试程序只使用官方指令 `add, sub, ori, lw, sw, beq, lui, jal, jr, nop` 和本题新指令；延迟槽里不会出现跳转指令；程序会执行到 `0x6ffc`。lw/sw 的地址字对齐，新指令的地址要求见各题。
- 伪代码里 PC 指本条指令的地址，右侧的值都取执行前的旧值；没写到的寄存器、内存不改。`||` 表示拼接，左边为高位。分支 offset 为字偏移，与 beq 相同。
- 用 MARS 验证时挂上本套的 `.class` 插件，并打开延迟分支（Settings → Delayed branching，命令行加 `db`）。
- 每题 20 个测试点（每个测试程序约 4000 条指令），只显示 PASS / FAIL / TLE / ERROR。TLE：结果正确，但运行的周期数超过了限制。上传全部 `.v`，每道题单独测评。

## T3 · lwhc · 低半字 1 的个数为偶数写到该号，奇数把个数写进 rt

```asm
lwhc rt, offset(base)
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:0 |
|---|---|---|---|---|
| 内容 | 110011 | base | rt | offset |

从 GPR[base] + sign_ext(offset) 读出一个字 word（地址字对齐）。c = word 低 16 位中 1 的个数。c 为偶数时把 word 写入编号为 c 的寄存器；c 为奇数时把 c（零扩展到 32 位）写入 GPR[rt]。

### 伪代码

```text
addr = GPR[base] + sign_ext(offset)
word = memory[addr]
c = word[15:0] 中 1 的个数
if c 是偶数:
    GPR[c] = word
else:
    GPR[rt] = zero_ext(c)
PC = PC + 4
```

### 样例

| 读出的 word | c | 写入 |
|---|---|---|
| `0x0000000f` | 4 | GPR[4] ← `0x0000000f` |
| `0x12340007` | 3 | GPR[rt] ← `0x00000003` |
| `0xabcdffff` | 16 | GPR[16] ← `0xabcdffff` |
| `0x0000fffe` | 15 | GPR[rt] ← `0x0000000f` |
