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

## T3 · ler · 读一个字 w，由 w ^ GPR[rt] 的前导 0 个数 c 算出 k，把 w 写入 GPR[3k + 1]

```asm
ler rt, offset(base)
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:0 |
|---|---|---|---|---|
| 内容 | 111011 | base | rt | offset |

从 GPR[base] + sign_ext(offset) 读出一个字 w，地址字对齐。clz(x) 是 32 位的 x 从第 31 位往下连续 0 的个数，x 为 0 时 clz(x) = 32。

### 伪代码

```text
addr = GPR[base] + sign_ext(offset)
w = Memory[addr]
x = w ^ GPR[rt]
c = clz(x)
k = (c[5:3] + c[2:0])[2:0]
d = 3 * k + 1
GPR[d] = w
PC = PC + 4
```

### 样例

| w | GPR[rt] | x | c | 结果 |
|---|---|---|---|---|
| `0x12345678` | `0x02345678` | `0x10000000` | 3 | k = 3：GPR[10] ← `0x12345678` |
| `0x00ff0000` | `0x00000000` | `0x00ff0000` | 8 | k = 1：GPR[4] ← `0x00ff0000` |
| `0x0000abcd` | `0x00001234` | `0x0000b9f9` | 16 | k = 2：GPR[7] ← `0x0000abcd` |
| `0xffff0000` | `0xffff0f00` | `0x00000f00` | 20 | k = 6：GPR[19] ← `0xffff0000` |
