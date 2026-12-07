# P6 · 11 月 28 日 · 第二套（上午）

## 通用约定

- 每题各用一份你自己的 P6 五级流水线 CPU（Verilog），三题分开加指令，原有指令保留（文件夹 `CPU-T1`、`CPU-T2`、`CPU-T3` 各一份）。不同题的新指令可能用同一个 opcode / funct。有延迟槽，复位 PC 为 `0x3000`。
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
- 每题上传它那一份 CPU 的全部 `.v`，单独测评。

## T1 · mji · imm[15] 为 1 时 GPR[rt] ← (GPR[rs] & ext) + popcount(GPR[rt])，否则 GPR[rt] ← (GPR[rt] 循环左移 imm[4:0] 位) ^ ext

```asm
mji rt, rs, imm
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:0 |
|---|---|---|---|---|
| 内容 | 011001 | rs | rt | imm |

popcount(x) 是 x 中 1 的个数。运算都取低 32 位。

### 伪代码

```text
ext = sign_ext(imm)
if imm[15] == 1:
    c = popcount(GPR[rt])
    GPR[rt] = (GPR[rs] & ext) + c
else:
    n = imm[4:0]
    GPR[rt] = (GPR[rt] 循环左移 n 位) ^ ext
PC = PC + 4
```

### 样例

| imm | GPR[rs] | GPR[rt] | 结果 |
|---|---|---|---|
| `0x8f0f` | `0x12345678` | `0x0000000f` | imm[15] = 1：c = 4，GPR[rt] ← `0x1234060c` |
| `0xfff0` | `0x000000ff` | `0x80000001` | imm[15] = 1：c = 2，GPR[rt] ← `0x000000f2` |
| `0x0104` | `0xabcdef01` | `0x80000001` | imm[15] = 0：n = 4，GPR[rt] ← `0x0000011c` |
| `0x7fff` | `0x00000000` | `0x12345678` | imm[15] = 0：n = 31，GPR[rt] ← `0x091a54c3` |
