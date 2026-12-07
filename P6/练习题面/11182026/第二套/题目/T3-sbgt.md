# P6 · 11 月 18 日 · 第二套（混合：2021 / 2022 / 2024 题型）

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

## T3 · sbgt · GPR[rt] 低字节比原字节大（无符号）就存进去，否则把原字节读回 rt

```asm
sbgt rt, offset(base)
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:0 |
|---|---|---|---|---|
| 内容 | 111010 | base | rt | offset |

addr = GPR[base] + sign_ext(offset)（不要求对齐），old 是地址 addr 处原来的那个字节，b 是 GPR[rt] 的低 8 位。把 b、old 都看作无符号数比较：b > old 时，把 b 存到地址 addr 处的字节（同一个字里其余 3 个字节不变），不写寄存器；否则不写内存，把 old 符号扩展后写入 GPR[rt]。

### 伪代码

```text
addr = GPR[base] + sign_ext(offset)
old = memory[addr]                     (1 个字节)
b = GPR[rt][7:0]
if b > old:                            (无符号)
    memory[addr] = b                   (1 个字节)
else:
    GPR[rt] = sign_ext(old)
PC = PC + 4
```

### 样例

| addr[1:0] | addr 所在的字 | old | b | 结果 |
|---|---|---|---|---|
| 0 | `0x00000010` | `0x10` | `0x20` | 存进去，这个字变成 `0x00000020`，不写寄存器 |
| 1 | `0x00002000` | `0x20` | `0x10` | GPR[rt] ← `0x00000020` |
| 3 | `0x7f000000` | `0x7f` | `0xff` | 存进去，这个字变成 `0xff000000`，不写寄存器 |
| 2 | `0x00800000` | `0x80` | `0x80` | GPR[rt] ← `0xffffff80` |
