# P6 · 11 月 29 日 · 第三套（晚上）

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

## T3 · lnb · 读一个字，挑出与 GPR[rt] 最低字节之差的绝对值最小的字节 idx，零扩展后写入 GPR[rt + idx]

```asm
lnb rt, offset(base)
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:0 |
|---|---|---|---|---|
| 内容 | 111011 | base | rt | offset |

地址字对齐，第 0 个字节是最低字节。保证 rt ≤ 28。

### 伪代码

```text
addr = GPR[base] + sign_ext(offset)
w = Memory[addr]
ref = GPR[rt][7:0]
best = 256
for i = 0 .. 3:
    d = |w[8i+7 : 8i] - ref|                字节和 ref 都按无符号数
    if d < best:
        best = d
        idx = i
GPR[rt + idx] = zero_ext(w[8idx+7 : 8idx])
PC = PC + 4
```

### 样例

| rt | w | ref = GPR[rt][7:0] | d(0 ~ 3) | 结果 |
|---|---|---|---|---|
| 8 | `0x501f0a64` | `0x1c` | 72、18、3、52 | idx = 2：GPR[8 + 2] = GPR[10] ← `0x0000001f` |
| 5 | `0x10203040` | `0x2c` | 20、4、12、28 | idx = 1：GPR[5 + 1] = GPR[6] ← `0x00000030` |
| 17 | `0x3a102030` | `0x38` | 8、24、40、2 | idx = 3：GPR[17 + 3] = GPR[20] ← `0x0000003a` |
| 20 | `0x05172939` | `0x3b` | 2、18、36、54 | idx = 0：GPR[20 + 0] = GPR[20] ← `0x00000039` |
