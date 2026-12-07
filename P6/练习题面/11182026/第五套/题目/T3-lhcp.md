# P6 · 11 月 18 日 · 第五套（晚上 · 混合：I 型掩码 / 链接到 rt / 条件写 base）

## 通用约定

- 在你自己的 P6 五级流水线 CPU（Verilog）上加本套三条指令，原有指令保留。有延迟槽，复位 PC 为 `0x3000`。
- 规格同官方 P6：顶层 `mips` 的端口与官方 tb（`mips_txt`）一致，IM、DM 在 tb 里，同步复位；乘除单元乘 5 个周期、除 10 个周期，Start / Busy 期间乘除类指令停在 D 级。
- 输出同官方 P6 tb：写寄存器 `%d@%h: $%d <= %h`，写内存 `%d@%h: *%h <= %h`（`sb`、`sh` 打印合并后的整个字）。时间不比较；写 `$0` 的输出不比较；寄存器写、内存写各自按先后顺序比较。
- 测试程序只用官方 P6 指令（`add, sub, and, or, slt, sltu, lui, addi, andi, ori, lb, lh, lw, sb, sh, sw, mult, multu, div, divu, mfhi, mflo, mthi, mtlo, beq, bne, jal, jr, nop`）和本题新指令。
  - `add`、`sub`、`addi` 不溢出，除数不为 0。
  - 每条乘除类指令执行完都会先 `mfhi`、`mflo`，才出现下一条乘除类指令（同官方约定）。
  - 延迟槽里不会出现跳转指令。程序会执行到 `0x6ffc`。
- 伪代码里 PC 指本条指令的地址，右侧的值都取执行前的旧值；没写到的寄存器、内存不改。`||` 表示拼接，左边为高位。分支 offset 为字偏移，与 beq 相同。
- 用 MARS 验证时挂上本套的 `.class` 插件，并打开延迟分支（Settings → Delayed branching，命令行加 `db`）。写 HI/LO 的结果用 `mfhi` / `mflo` 看。
- 每题 20 个测试点，每个测试程序约 4000 条指令；只显示 PASS / FAIL / TLE / FAST / ERROR。
  - 周期范围同官方：01～16 号点按官方 Hazard-Calculator 的公式，即标准 −0.2×Δ ～ 标准 +0.7×Δ，Δ = 不转发时多出来的周期。
  - 17～20 号点只比标准多 2%。
  - TLE：结果正确，但周期数超过上限。FAST：结果正确，但周期数比下限还少。
- 上传全部 `.v`，每道题单独测评。

## T3 · lhcp · 读一个半字：比 GPR[rt] 大就写 rt，否则写 base

```asm
lhcp rt, offset(base)
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:0 |
|---|---|---|---|---|
| 内容 | 110111 | base | rt | offset |

addr = GPR[base] + sign_ext(offset)（半字对齐），h 是地址 addr 处的半字符号扩展到 32 位的结果。把 h 和 GPR[rt] 都看作有符号数：h > GPR[rt] 时把 h 写入 GPR[rt]；否则把 h 写入 GPR[base]。

### 伪代码

```text
addr = GPR[base] + sign_ext(offset)
h = sign_ext(memory[addr])           (半字)
if h > GPR[rt]:                       (有符号)
    GPR[rt] = h
else:
    GPR[base] = h
PC = PC + 4
```

### 样例

| addr[1:0] | addr 所在的字 | GPR[rt] | 结果 |
|---|---|---|---|
| 0 | `0x00000010` | `0x00000005` | 16 > 5：GPR[rt] ← `0x00000010` |
| 0 | `0x00000010` | `0x00000020` | 16 ≤ 32：GPR[base] ← `0x00000010` |
| 2 | `0xfffe0000` | `0x00000003` | -2 ≤ 3：GPR[base] ← `0xfffffffe` |
| 2 | `0x80000001` | `0x80000000` | -32768 > -2147483648：GPR[rt] ← `0xffff8000` |
| 0 | `0x12347fff` | `0x00007fff` | 32767 ≤ 32767：GPR[base] ← `0x00007fff` |
