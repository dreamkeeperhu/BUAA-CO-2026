# P4 · 11 月 10 日 · 第五套（晚上）

## 通用约定

- 在你自己的 P4 单周期 CPU（Verilog）上加本套三条指令，原有指令保留。不考虑延迟槽，复位 PC 为 `0x3000`。
- 规格同官方 P4：顶层 `module mips(input clk, input reset)`，同步复位；IM 4096×32（`0x3000～0x6ffc`），DM 3072×32（`0x0000～0x2ffc`）。
- 输出格式同官方：写寄存器 `@%h: $%d <= %h`，写内存 `@%h: *%h <= %h`；写 `$0` 的输出不比较。
- 测试程序只使用官方指令 `add, sub, ori, lw, sw, beq, lui, jal, jr, nop` 和本题新指令；访存地址字对齐，覆盖 `0x0000～0x2ffc`；程序会执行到 `0x6ffc`。
- 伪代码里右侧的值都取执行前的旧值；没写到的寄存器、内存不改。`||` 表示拼接，左边为高位。分支 offset 为字偏移，与 beq 相同。
- 每题 20 个测试点（每个测试程序约 4000 条指令），只显示 PASS / FAIL / ERROR。上传全部 `.v`（含头文件），每道题单独测评。

## T1 · cmp3 · 三态比较

```asm
cmp3 rd, rs, rt
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:11 | 10:6 | 5:0 |
|---|---|---|---|---|---|---|
| 内容 | 000000 | rs | rt | rd | 00000 | 111000 |

把 GPR[rs]、GPR[rt] 看作有符号数比较：前者大写 1，相等写 0，前者小写 -1（0xffffffff），写入 GPR[rd]。

### 伪代码

```text
if GPR[rs] > GPR[rt]:     GPR[rd] = 1          (有符号)
elif GPR[rs] == GPR[rt]:  GPR[rd] = 0
else:                     GPR[rd] = 0xffffffff
PC = PC + 4
```

### 样例

| rs | rt | 写入 rd |
|---|---|---|
| `0x00000001` | `0x00000002` | `0xffffffff` |
| `0x00000002` | `0x00000001` | `0x00000001` |
| `0xffffffff` | `0x00000000` | `0xffffffff` |
| `0x7fffffff` | `0x80000000` | `0x00000001` |
| `0x80000000` | `0x7fffffff` | `0xffffffff` |
| `0xffffffff` | `0xffffffff` | `0x00000000` |
