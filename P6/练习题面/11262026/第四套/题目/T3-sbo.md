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

## T3 · sbo · 取出地址处的字节 t，按 1 的个数把它合并进 GPR[rt] 的各个字节，结果写回内存中该地址所在的字

```asm
sbo rt, offset(base)
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:0 |
|---|---|---|---|---|
| 内容 | 111010 | base | rt | offset |

addr = GPR[base] + sign_ext(offset)，不要求对齐；t 是地址 addr 处的那个字节。对 GPR[rt] 的 4 个字节逐个看：若这个字节与 t 不相等，并且 t 中 1 的个数多于这个字节中 1 的个数，就把它换成 t，否则不变。得到的 32 位结果写入内存，写到 addr 所在的那个字，即地址 addr & ~3 处的整个字。不写寄存器。

### 伪代码

```text
addr = GPR[base] + sign_ext(offset)
t = 地址 addr 处的字节
v = GPR[rt]
for j = 0 .. 3:
    b = v[8j+7 : 8j]
    if b != t and popcount(t) > popcount(b):
        v[8j+7 : 8j] = t
memory[addr & ~3] = v
PC = PC + 4
```

### 样例

| addr 的低 2 位 | addr 所在的字 | t | GPR[rt] | 写回内存的字 |
|---|---|---|---|---|
| 0 | `0x000000f0` | `0xf0` | `0x01030700` | `0xf0f0f0f0` |
| 1 | `0x0000ff00` | `0xff` | `0x00ff0f01` | `0xffffffff` |
| 3 | `0x55000000` | `0x55` | `0xaa0f5501` | `0xaa0f5555` |
| 2 | `0x00130000` | `0x13` | `0x13131313` | `0x13131313` |
