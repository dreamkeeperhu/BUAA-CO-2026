# P4 上机模拟 · 第三套

## 通用约定

- 在你自己的 P4 单周期 CPU（Verilog）上加本套三条指令，原有指令保留。不考虑延迟槽，复位 PC 为 `0x3000`。
- 规格同官方 P4：顶层 `module mips(input clk, input reset)`，同步复位；IM 4096×32（`0x3000～0x6ffc`），DM 3072×32（`0x0000～0x2ffc`）。
- 输出格式同官方：写寄存器 `@%h: $%d <= %h`，写内存 `@%h: *%h <= %h`；写 `$0` 的输出不比较。
- 测试程序只使用官方指令 `add, sub, ori, lw, sw, beq, lui, jal, jr, nop` 和本题新指令；访存地址字对齐，覆盖 `0x0000～0x2ffc`；程序会执行到 `0x6ffc`。
- 伪代码里右侧的值都取执行前的旧值；没写到的寄存器、内存不改。`||` 表示拼接，左边为高位。分支 offset 为字偏移，与 beq 相同。
- 每题 20 个测试点（每个测试程序约 4000 条指令），只显示 PASS / FAIL / ERROR。上传全部 `.v`（含头文件），每道题单独测评。

## T3 · lhmax · 取较大的半字

```asm
lhmax rt, offset(base)
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:0 |
|---|---|---|---|---|
| 内容 | 111010 | base | rt | offset |

从 GPR[base] + sign_ext(offset) 读出一个字，把它的高半字和低半字都看作 16 位有符号数，取较大的一个（相等时取哪个都一样），符号扩展为 32 位后写入 GPR[rt]。

### 伪代码

```text
addr = GPR[base] + sign_ext(offset)
word = memory[addr]
if word[31:16] > word[15:0]:      (16 位有符号比较)
    GPR[rt] = sign_ext(word[31:16])
else:
    GPR[rt] = sign_ext(word[15:0])
PC = PC + 4
```

### 样例

| 读出的字 | 写入 rt |
|---|---|
| `0x7fff8000` | `0x00007fff` |
| `0x80007fff` | `0x00007fff` |
| `0xffff0001` | `0x00000001` |
| `0x0001fffe` | `0x00000001` |
| `0x12341234` | `0x00001234` |
