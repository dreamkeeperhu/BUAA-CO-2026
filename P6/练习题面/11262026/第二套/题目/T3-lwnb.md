# P6 · 11 月 26 日 · 第二套（仿 2020 msub / 2022 jabs / 2022 lwmx：减去有符号积并取出 HI / 目标再加 |差| 条并链接 / 和 GPR[rt] 比大小写 rt ± 1）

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
  - 17～20 号点只比标准多 2%，也不能比标准少 0.5% 以上（少了同样不过，和官方课上一样）。
  - TLE：结果正确，但周期数超过上限。FAST：结果正确，但周期数比下限还少。
- 上传全部 `.v`，每道题单独测评。

## T3 · lwnb · 读出的字比 GPR[rt] 大（有符号）就写入 GPR[rt + 1]，否则写入 GPR[rt − 1]

```asm
lwnb rt, offset(base)
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:0 |
|---|---|---|---|---|
| 内容 | 111010 | base | rt | offset |

从 GPR[base] + sign_ext(offset) 读出一个字 w（地址字对齐）。把 w 和 GPR[rt] 都看作 32 位有符号数比较：w > GPR[rt] 时，把 w 写入 GPR[rt + 1]；否则把 w 写入 GPR[rt − 1]。保证 1 ≤ rt ≤ 30。

### 伪代码

```text
addr = GPR[base] + sign_ext(offset)
w = memory[addr]
if w > GPR[rt]:                 (有符号比较)
    GPR[rt + 1] = w
else:
    GPR[rt - 1] = w
PC = PC + 4
```

### 样例

| w | GPR[rt] | 结果 |
|---|---|---|
| `0x00000010` | `0x00000005` | w > GPR[rt]：GPR[rt + 1] ← `0x00000010` |
| `0x00000003` | `0x00000040` | w ≤ GPR[rt]：GPR[rt − 1] ← `0x00000003` |
| `0x7fffffff` | `0x12345678` | w > GPR[rt]：GPR[rt + 1] ← `0x7fffffff` |
| `0x00001000` | `0x00002000` | w ≤ GPR[rt]：GPR[rt − 1] ← `0x00001000` |
