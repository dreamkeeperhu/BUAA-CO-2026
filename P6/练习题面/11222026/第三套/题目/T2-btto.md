# P6 · 11 月 22 日 · 第三套（真题加强：{HI, LO} 减积的绝对值 / 按汉明距离三选一 / 写不超过 x 的最大质数号）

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

## T2 · btto · 按汉明距离三选一：跳并写 rt，或不跳写 rs，或作废延迟槽并写 rs

```asm
btto rs, rt, label
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:0 |
|---|---|---|---|---|
| 内容 | 011011 | rs | rt | offset |

hd = GPR[rs] ^ GPR[rt] 中 1 的个数（汉明距离，0 ～ 32）。① hd < 8：按 offset 跳转（同 beq），延迟槽指令照常执行，并把 hd 写入 GPR[rt]。② 8 ≤ hd ≤ 24：不跳转，延迟槽指令照常执行，把 GPR[rt] 算术右移 hd 位的结果写入 GPR[rs]。③ hd > 24：不跳转，作废延迟槽里的那条指令（它不执行），把 GPR[rs] | GPR[rt] 写入 GPR[rs]。

### 伪代码

```text
I:    hd = popcount(GPR[rs] ^ GPR[rt])
      if hd < 8:
          GPR[rt] = hd
      elif hd <= 24:
          GPR[rs] = GPR[rt] >>> hd          (算术右移)
      else:
          GPR[rs] = GPR[rs] | GPR[rt]
I+1:  if hd < 8:
          PC = PC + 4 + sign_ext(offset) || 00    (延迟槽指令照常执行)
      elif hd > 24:
          延迟槽指令作废，PC = PC + 8
```

### 样例

| GPR[rs] | GPR[rt] | 结果 |
|---|---|---|
| `0x0000000f` | `0x00000003` | hd = 2：GPR[rt] ← `0x00000002`，跳 |
| `0x0000ffff` | `0x80000000` | hd = 17：GPR[rs] ← `0xffffc000`，不跳 |
| `0xfffffff0` | `0x00000000` | hd = 28：GPR[rs] ← `0xfffffff0`，不跳，延迟槽作废 |
| `0x12345678` | `0x12345678` | hd = 0：GPR[rt] ← `0x00000000`，跳 |
