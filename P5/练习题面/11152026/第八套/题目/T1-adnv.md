# P5 · 11 月 15 日 · 第八套（晚上）

## 通用约定

- 在你自己的 P5 五级流水线 CPU（Verilog）上加本套三条指令，原有指令保留。有延迟槽，复位 PC 为 `0x3000`。
- 规格同官方 P5：顶层 `module mips(input clk, input reset)`，同步复位；IM 4096×32（`0x3000～0x6ffc`），DM 3072×32（`0x0000～0x2ffc`）。
- 输出格式同官方：写寄存器 `%d@%h: $%d <= %h`，写内存 `%d@%h: *%h <= %h`（最前面是 `$time`）。时间不比较；写 `$0` 的输出不比较；寄存器写、内存写各自按先后顺序比较。
- 测试程序只使用官方指令 `add, sub, ori, lw, sw, beq, lui, jal, jr, nop` 和本题新指令；延迟槽里不会出现跳转指令；程序会执行到 `0x6ffc`。lw/sw 的地址字对齐，新指令的地址要求见各题。
- 伪代码里 PC 指本条指令的地址，右侧的值都取执行前的旧值；没写到的寄存器、内存不改。`||` 表示拼接，左边为高位。分支 offset 为字偏移，与 beq 相同。
- 用 MARS 验证时挂上本套的 `.class` 插件，并打开延迟分支（Settings → Delayed branching，命令行加 `db`）。
- 每题 20 个测试点（每个测试程序约 4000 条指令），只显示 PASS / FAIL / TLE / ERROR。TLE：结果正确，但运行的周期数超过了限制。上传全部 `.v`，每道题单独测评。

## T1 · adnv · 有符号加立即数，溢出时写入取反后的立即数

```asm
adnv rt, rs, imm
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:0 |
|---|---|---|---|---|
| 内容 | 011100 | rs | rt | imm |

把 GPR[rs] 和 sign_ext(imm) 都看作有符号数相加，结果记为 temp（按 33 位有符号算）。没有溢出时把 temp[31:0] 写入 GPR[rt]；溢出时把 imm 按位取反后零扩展到 32 位，写入 GPR[rt]。

### 伪代码

```text
temp = GPR[rs] + sign_ext(imm)           (有符号，按 33 位算)
if temp[32] == temp[31]:                 (没有溢出)
    GPR[rt] = temp[31:0]
else:
    GPR[rt] = zero_ext(~imm)
PC = PC + 4
```

### 样例

| GPR[rs] | imm | 结果 |
|---|---|---|
| `0x7fffffff` | `0x0001` | GPR[rt] ← `0x0000fffe` |
| `0x7ffffffe` | `0x0001` | GPR[rt] ← `0x7fffffff` |
| `0x80000000` | `0xffff` | GPR[rt] ← `0x00000000` |
| `0x12345678` | `0x8000` | GPR[rt] ← `0x1233d678` |
| `0x80001234` | `0x8000` | GPR[rt] ← `0x00007fff` |
