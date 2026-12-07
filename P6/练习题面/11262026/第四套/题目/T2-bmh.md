# P6 · 11 月 26 日 · 第四套（下午）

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

## T2 · bmh · 总是链接 $31；rs、rt 字段相同时跳 offset，最低位相同时跳到 (GPR[rs] + HI) << 2，否则不跳

```asm
bmh rs, rt, label
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:0 |
|---|---|---|---|---|
| 内容 | 011110 | rs | rt | offset |

不论哪种情况，都把 PC + 8 写入 GPR[31]。若 rs 字段与 rt 字段相同：按 offset 跳转，同 beq。否则，若 rs 字段的最低位与 rt 字段的最低位相同：跳到 (GPR[rs] + HI) << 2 给出的地址，运算都取低 32 位。其余情况：不跳转。三种情况下延迟槽指令都照常执行。

### 伪代码

```text
I:    GPR[31] = PC + 8
      if rs == rt:
          taken = 1;  target = PC + 4 + sign_ext(offset) || 00
      elif rs[0] == rt[0]:
          taken = 1;  target = (GPR[rs] + HI) << 2
      else:
          taken = 0
I+1:  if taken:
          PC = target
```

### 样例

| 指令 | 结果 |
|---|---|
| `bmh $8, $8, L` | rs == rt：GPR[31] ← PC + 8，跳到 L |
| `bmh $8, $10, L`，GPR[8] = `0x00000c10`，HI = `0x00000010` | 编号奇偶相同：GPR[31] ← PC + 8，跳到 0x00000c20 << 2 = `0x00003080` |
| `bmh $8, $9, L` | 编号奇偶不同：GPR[31] ← PC + 8，不跳 |
