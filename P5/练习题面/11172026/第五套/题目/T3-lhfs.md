# P5 · 11 月 17 日 · 第五套（下午 · 仿 2024 第一套）

## 通用约定

- 在你自己的 P5 五级流水线 CPU（Verilog）上加本套三条指令，原有指令保留。有延迟槽，复位 PC 为 `0x3000`。
- 规格同官方 P5：顶层 `module mips(input clk, input reset)`，同步复位；IM 4096×32（`0x3000～0x6ffc`），DM 3072×32（`0x0000～0x2ffc`）。
- 输出格式同官方：写寄存器 `%d@%h: $%d <= %h`，写内存 `%d@%h: *%h <= %h`（最前面是 `$time`）。时间不比较；写 `$0` 的输出不比较；寄存器写、内存写各自按先后顺序比较。
- 测试程序只使用官方指令 `add, sub, ori, lw, sw, beq, lui, jal, jr, nop` 和本题新指令；延迟槽里不会出现跳转指令；程序会执行到 `0x6ffc`。lw/sw 的地址字对齐，新指令的地址要求见各题。
- 伪代码里 PC 指本条指令的地址，右侧的值都取执行前的旧值；没写到的寄存器、内存不改。`||` 表示拼接，左边为高位。分支 offset 为字偏移，与 beq 相同。
- 用 MARS 验证时挂上本套的 `.class` 插件，并打开延迟分支（Settings → Delayed branching，命令行加 `db`）。
- 每题 20 个测试点（每个测试程序约 4000 条指令），只显示 PASS / FAIL / TLE / FAST / ERROR。周期范围同官方：01～16 号点按官方 Hazard-Calculator 的公式（标准 −0.2×Δ ～ 标准 +0.7×Δ，Δ = 不转发时多出来的周期），17～20 号点只比标准多 2%。TLE：结果正确，但周期数超过上限；FAST：结果正确，但周期数比下限还少（多半是从功能部件直接转发了）。上传全部 `.v`，每道题单独测评。

## T3 · lhfs · 半字能用 8 位有符号数表示写 base（符号扩展），否则写 rt（零扩展）

```asm
lhfs rt, offset(base)
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:0 |
|---|---|---|---|---|
| 内容 | 110011 | base | rt | offset |

addr = GPR[base] + sign_ext(offset)，地址半字对齐（addr[0] = 0）。h = addr 处的半字（addr[1] = 0 时是那个字的低 16 位，= 1 时是高 16 位）。如果 h 等于它自己的低 8 位符号扩展到 16 位的结果，把 sign_ext(h) 写入 GPR[base]；否则把 zero_ext(h) 写入 GPR[rt]。

### 伪代码

```text
addr = GPR[base] + sign_ext(offset)
word = memory[addr 所在的字]
h = addr[1] ? word[31:16] : word[15:0]
if h == sign_ext(h[7:0]):                 (8 位符号扩展到 16 位)
    GPR[base] = sign_ext(h)
else:
    GPR[rt] = zero_ext(h)
PC = PC + 4
```

### 样例

| addr | word | h | 写入 |
|---|---|---|---|
| `0x00000100` | `0x0005ff80` | `0xff80` | GPR[base] ← `0xffffff80` |
| `0x00000102` | `0x0005ff80` | `0x0005` | GPR[base] ← `0x00000005` |
| `0x00000100` | `0xff7f0080` | `0x0080` | GPR[rt] ← `0x00000080` |
| `0x00000102` | `0xff7f0080` | `0xff7f` | GPR[rt] ← `0x0000ff7f` |
