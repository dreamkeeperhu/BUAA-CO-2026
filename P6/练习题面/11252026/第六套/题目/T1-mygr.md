# P6 · 11 月 25 日 · 第六套（仿 2025 第一场（加难）：特征码之差写 rd、按大小写 HI、LO / 总是链接、按字段三种跳法 / M 级 WD 按奇偶写 rt 或 rt + 1）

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

## T1 · mygr · 两个数的特征码之差写入 rd，再按特征码大小写 HI、LO

```asm
mygr rd, rs, rt
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:11 | 10:6 | 5:0 |
|---|---|---|---|---|---|---|
| 内容 | 000000 | rs | rt | rd | 00000 | 101111 |

把一个 32 位数按 4 位一组分成 8 组（从低位起第 i 组，i = 0 ～ 7）。每组 g 的权值 = clz4(g) × 2 + popcount(g)：clz4(g) 是 g 这 4 位里前导 0 的个数（g = 0 时为 4），popcount(g) 是 g 里 1 的个数。特征码 code(x) = Σ 权值(第 i 组) × (i + 1)。A = code(GPR[rs])，B = code(GPR[rt])。把 A − B（按 32 位有符号数）写入 GPR[rd]，过程与普通计算指令一致。同时在乘除部件里：A > B 时 HI ← GPR[rs]、LO ← GPR[rt]；A < B 时 HI ← GPR[rt]、LO ← GPR[rs]；A == B 时 HI ← GPR[rs] & GPR[rt]、LO ← GPR[rs] | GPR[rt]。乘除部件 Busy 持续 5 个周期。

### 伪代码

```text
function code(x):
    s = 0
    for i = 0 .. 7:
        g = x[4i+3 : 4i]
        s = s + (clz4(g) * 2 + popcount(g)) * (i + 1)
    return s

A = code(GPR[rs])
B = code(GPR[rt])
GPR[rd] = A - B                     (32 位)
if A > B:      HI = GPR[rs];  LO = GPR[rt]
else if A < B: HI = GPR[rt];  LO = GPR[rs]
else:          HI = GPR[rs] & GPR[rt];  LO = GPR[rs] | GPR[rt]
乘除部件 Busy 5 个周期
PC = PC + 4
```

### 样例

| GPR[rs] | GPR[rt] | A | B | 写入 GPR[rd] | HI | LO |
|---|---|---|---|---|---|---|
| `0x00000000` | `0x0000000f` | 288 | 284 | `0x00000004` | `0x00000000` | `0x0000000f` |
| `0x00000003` | `0x00000005` | 286 | 284 | `0x00000002` | `0x00000003` | `0x00000005` |
| `0x10000000` | `0x00000001` | 280 | 287 | `0xfffffff9` | `0x00000001` | `0x10000000` |
| `0x00000060` | `0x000000a0` | 280 | 276 | `0x00000004` | `0x00000060` | `0x000000a0` |
