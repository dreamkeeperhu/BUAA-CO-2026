# P6 · 11 月 19 日 · 第四套（下午 · 加难：字节排序 / 测位清位 / 按值定目的）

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

## T2 · btcl · 测 GPR[rs] 的第 k 位：为 1 就清掉并跳转，为 0 就让 GPR[rt] 加 1 并作废延迟槽

```asm
btcl rs, rt, label
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:0 |
|---|---|---|---|---|
| 内容 | 011111 | rs | rt | offset |

k = GPR[rt] 的低 5 位，c = GPR[rs] 的第 k 位（最低位为第 0 位）。c = 1 时：把 GPR[rs] 的第 k 位清 0 后写回 GPR[rs]，并按 offset 跳转（同 beq），延迟槽指令照常执行。c = 0 时：把 GPR[rt] + 1 写入 GPR[rt]，不跳转，并且作废延迟槽里的那条指令（它不执行）。

### 伪代码

```text
I:    k = GPR[rt][4:0]
      c = GPR[rs][k]
      if c == 1:
          GPR[rs] = GPR[rs] & ~(1 << k)
      else:
          GPR[rt] = GPR[rt] + 1
I+1:  if c == 1:
          PC = PC + 4 + sign_ext(offset) || 00    (延迟槽指令照常执行)
      else:
          延迟槽指令作废，PC = PC + 8
```

### 样例

| GPR[rs] | GPR[rt] | 结果 |
|---|---|---|
| `0x000000f0` | `0x00000004` | k = 4，第 4 位是 1：GPR[rs] ← `0x000000e0`，跳 |
| `0x000000f0` | `0x00000003` | k = 3，第 3 位是 0：GPR[rt] ← `0x00000004`，不跳，延迟槽作废 |
| `0x80000000` | `0x0000001f` | k = 31，第 31 位是 1：GPR[rs] ← `0x00000000`，跳 |
| `0x80000000` | `0xffffffe0` | k = 0，第 0 位是 0：GPR[rt] ← `0xffffffe1`，不跳，延迟槽作废 |
| `0xffffffff` | `0x00000021` | k = 1，第 1 位是 1：GPR[rs] ← `0xfffffffd`，跳 |
