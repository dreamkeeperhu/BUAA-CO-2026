# P6 · 11 月 26 日 · 第一套（仿 2024 crt / 2023 btheq / 2022 lwm：循环移位之和比大小 / 最高位 1 位置相同才跳 / 目的 = (w − GPR[rt]) 的低 5 位）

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

## T1 · crs · GPR[rs]、GPR[rt] 各自 32 种循环移位之和按有符号数比大小：大写 1，小写 −1，相等不写

```asm
crs rd, rs, rt
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:11 | 10:6 | 5:0 |
|---|---|---|---|---|---|---|
| 内容 | 000000 | rs | rt | rd | 00000 | 101100 |

S(x) 是 x 循环左移 0、1、…、31 位得到的 32 个数之和（取低 32 位）。a = S(GPR[rs])，b = S(GPR[rt])，把 a、b 都看作 32 位有符号数比较：a > b 时把 1 写入 GPR[rd]；a < b 时把 −1（`0xffffffff`）写入 GPR[rd]；a == b 时不写寄存器。

### 伪代码

```text
function S(x):
    s = 0
    for k = 0 .. 31:
        s = s + ((x << k) | (x >> (32 - k)))      (x 循环左移 k 位；k = 0 时就是 x)
    return s                                    (取低 32 位)

a = S(GPR[rs]);  b = S(GPR[rt])              (都看作 32 位有符号数)
if a > b:     GPR[rd] = 1
elif a < b:   GPR[rd] = -1
else:         不写寄存器
PC = PC + 4
```

### 样例

| GPR[rs] | GPR[rt] | a = S(GPR[rs]) | b = S(GPR[rt]) | 结果 |
|---|---|---|---|---|
| `0x00000003` | `0x00000007` | `0xfffffffe` | `0xfffffffd` | GPR[rd] ← `0x00000001` |
| `0x000000ff` | `0x0000000f` | `0xfffffff8` | `0xfffffffc` | GPR[rd] ← `0xffffffff` |
| `0x80000000` | `0xc0000000` | `0xffffffff` | `0xfffffffe` | GPR[rd] ← `0x00000001` |
| `0x12345678` | `0x0000ffff` | `0xfffffff3` | `0xfffffff0` | GPR[rd] ← `0x00000001` |
