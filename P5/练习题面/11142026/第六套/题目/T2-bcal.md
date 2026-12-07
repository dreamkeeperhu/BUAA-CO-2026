# P5 · 11 月 14 日 · 第六套（细节专项）

## 通用约定

- 在你自己的 P5 五级流水线 CPU（Verilog）上加本套三条指令，原有指令保留。有延迟槽，复位 PC 为 `0x3000`。
- 规格同官方 P5：顶层 `module mips(input clk, input reset)`，同步复位；IM 4096×32（`0x3000～0x6ffc`），DM 3072×32（`0x0000～0x2ffc`）。
- 输出格式同官方：写寄存器 `%d@%h: $%d <= %h`，写内存 `%d@%h: *%h <= %h`（最前面是 `$time`）。时间不比较；写 `$0` 的输出不比较；寄存器写、内存写各自按先后顺序比较。
- 测试程序只使用官方指令 `add, sub, ori, lw, sw, beq, lui, jal, jr, nop` 和本题新指令；延迟槽里不会出现跳转指令；程序会执行到 `0x6ffc`。lw/sw 的地址字对齐，新指令的地址要求见各题。
- 伪代码里 PC 指本条指令的地址，右侧的值都取执行前的旧值；没写到的寄存器、内存不改。`||` 表示拼接，左边为高位。分支 offset 为字偏移，与 beq 相同。
- 用 MARS 验证时挂上本套的 `.class` 插件，并打开延迟分支（Settings → Delayed branching，命令行加 `db`）。
- 每题 20 个测试点（每个测试程序约 4000 条指令），只显示 PASS / FAIL / TLE / ERROR。TLE：结果正确，但运行的周期数超过了限制。上传全部 `.v`，每道题单独测评。

## T2 · bcal · 无符号相加有进位则跳转并链接，否则作废延迟槽

```asm
bcal rs, rt, label
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:0 |
|---|---|---|---|---|
| 内容 | 011011 | rs | rt | offset |

把 GPR[rs]、GPR[rt] 看作无符号数相加。和超出 32 位（产生进位）时：把 PC + 8 写入 GPR[rt]，并按 offset 跳转（同 beq），延迟槽指令照常执行；否则不跳转、不写寄存器，并且作废延迟槽里的那条指令（它不执行）。

### 伪代码

```text
I:    sum = zero_ext(GPR[rs]) + zero_ext(GPR[rt])     (33 位)
      cond = sum[32]
      if cond:
          GPR[rt] = PC + 8
I+1:  if cond:
          PC = PC + 4 + sign_ext(offset) || 00   (延迟槽指令照常执行)
      else:
          作废延迟槽指令（不执行），PC = PC + 8
```

### 样例

| GPR[rs] | GPR[rt] | 结果 |
|---|---|---|
| `0xffffffff` | `0x00000001` | 跳，GPR[rt] ← PC + 8 |
| `0xfffffffe` | `0x00000001` | 不跳，作废延迟槽 |
| `0x80000000` | `0x80000000` | 跳，GPR[rt] ← PC + 8 |
| `0x7fffffff` | `0x7fffffff` | 不跳，作废延迟槽 |
