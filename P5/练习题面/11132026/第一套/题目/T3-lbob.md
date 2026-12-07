# P5 · 11 月 13 日 · 第一套（上午）

## 通用约定

- 在你自己的 P5 五级流水线 CPU（Verilog）上加本套三条指令，原有指令保留。有延迟槽，复位 PC 为 `0x3000`。
- 规格同官方 P5：顶层 `module mips(input clk, input reset)`，同步复位；IM 4096×32（`0x3000～0x6ffc`），DM 3072×32（`0x0000～0x2ffc`）。
- 输出格式同官方：写寄存器 `%d@%h: $%d <= %h`，写内存 `%d@%h: *%h <= %h`（最前面是 `$time`）。时间不比较；写 `$0` 的输出不比较；寄存器写、内存写各自按先后顺序比较。
- 测试程序只使用官方指令 `add, sub, ori, lw, sw, beq, lui, jal, jr, nop` 和本题新指令；延迟槽里不会出现跳转指令；程序会执行到 `0x6ffc`。lw/sw 的地址字对齐，新指令的地址要求见各题。
- 伪代码里 PC 指本条指令的地址，右侧的值都取执行前的旧值；没写到的寄存器、内存不改。`||` 表示拼接，左边为高位。分支 offset 为字偏移，与 beq 相同。
- 用 MARS 验证时挂上本套的 `.class` 插件，并打开延迟分支（Settings → Delayed branching，命令行加 `db`）。
- 每题 20 个测试点（每个测试程序约 4000 条指令），只显示 PASS / FAIL / TLE / ERROR。TLE：结果正确，但运行的周期数超过了限制。上传全部 `.v`，每道题单独测评。

## T3 · lbob · 读字节：奇数写 base，偶数写 rt

```asm
lbob rt, offset(base)
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:0 |
|---|---|---|---|---|
| 内容 | 110111 | base | rt | offset |

地址 addr = GPR[base] + sign_ext(offset)，按字节寻址（不要求对齐）。取出 addr 处的字节 byte（addr[1:0] = 0 是所在字的最低 8 位，= 3 是最高 8 位），零扩展成 32 位。byte 是奇数时写入 GPR[base]；是偶数时写入 GPR[rt]。

### 伪代码

```text
addr = GPR[base] + sign_ext(offset)
word = memory[addr 31..2 || 00]
byte = word[8 × addr[1:0] + 7 : 8 × addr[1:0]]
if byte[0] == 1:
    GPR[base] = zero_ext(byte)
else:
    GPR[rt] = zero_ext(byte)
PC = PC + 4
```

### 样例

| 指令 | 该地址所在的字 | byte | 写入 |
|---|---|---|---|
| `lbob $8, 0($9)`（GPR[9] = `0x100`） | `0x80fe7f02` | `0x02` | GPR[8] ← `0x00000002` |
| `lbob $8, 1($9)` | `0x80fe7f02` | `0x7f` | GPR[9] ← `0x0000007f` |
| `lbob $8, 2($9)` | `0x80fe7f02` | `0xfe` | GPR[8] ← `0x000000fe` |
| `lbob $8, 3($9)` | `0x80fe7f02` | `0x80` | GPR[8] ← `0x00000080` |
