# P6 · 11 月 28 日 · 第四套（下午）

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

## T1 · wtz · Y 在 rt 字段为 0 时取 HI，否则取 GPR[rt]；A、B 分别是 GPR[rs]、Y 的 32 种循环左移结果之和，无符号比较：A > B 写 1，A < B 写 0xffffffff，相等写 0

```asm
wtz rd, rs, rt
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:11 | 10:6 | 5:0 |
|---|---|---|---|---|---|---|
| 内容 | 000000 | rs | rt | rd | 00000 | 101100 |

循环左移 0～31 位共 32 种结果，每次累加只保留低 32 位。结果写入 GPR[rd]。不改 HI、LO。

### 伪代码

```text
if rt == 0:
    Y = HI
else:
    Y = GPR[rt]
A = 0
B = 0
for i = 0 to 31:
    A = A + (GPR[rs] 循环左移 i 位)          A、B 都是 32 位，溢出不管
    B = B + (Y 循环左移 i 位)
if A > B:                                    无符号比较
    GPR[rd] = 0x00000001
else if A < B:
    GPR[rd] = 0xffffffff
else:
    GPR[rd] = 0x00000000
PC = PC + 4
```

### 样例

| rt 字段 | GPR[rs] | Y | A | B | 结果 |
|---|---|---|---|---|---|
| 不为 0 | `0x00000003` | GPR[rt] = `0x00000007` | `0xfffffffe` | `0xfffffffd` | A > B：GPR[rd] ← `0x00000001` |
| 0 | `0x0000ff00` | HI = `0x00ff0000` | `0xfffffff8` | `0xfffffff8` | A == B：GPR[rd] ← `0x00000000` |
| 0 | `0x80000001` | HI = `0x00000001` | `0xfffffffe` | `0xffffffff` | A < B：GPR[rd] ← `0xffffffff` |
| 不为 0 | `0x12345678` | GPR[rt] = `0x0000ffff` | `0xfffffff3` | `0xfffffff0` | A > B：GPR[rd] ← `0x00000001` |
