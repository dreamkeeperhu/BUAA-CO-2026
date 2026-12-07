# P4 上机模拟 · 第二套

## 通用约定

- 在你自己的 P4 单周期 CPU（Verilog）上加本套三条指令，原有指令保留。不考虑延迟槽，复位 PC 为 `0x3000`。
- 规格同官方 P4：顶层 `module mips(input clk, input reset)`，同步复位；IM 4096×32（`0x3000～0x6ffc`），DM 3072×32（`0x0000～0x2ffc`）。
- 输出格式同官方：写寄存器 `@%h: $%d <= %h`，写内存 `@%h: *%h <= %h`；写 `$0` 的输出不比较。
- 测试程序只使用官方指令 `add, sub, ori, lw, sw, beq, lui, jal, jr, nop` 和本题新指令；访存地址字对齐，覆盖 `0x0000～0x2ffc`；程序会执行到 `0x6ffc`。
- 伪代码里右侧的值都取执行前的旧值；没写到的寄存器、内存不改。`||` 表示拼接，左边为高位。分支 offset 为字偏移，与 beq 相同。
- 每题 20 个测试点（每个测试程序约 4000 条指令），只显示 PASS / FAIL / ERROR。上传全部 `.v`（含头文件），每道题单独测评。

## T3 · swpar · 按奇偶选存储地址

```asm
swpar rt, offset(base)
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:0 |
|---|---|---|---|---|
| 内容 | 111100 | base | rt | offset |

按 sw 的方式算出地址 addr = GPR[base] + sign_ext(offset)。GPR[rt] 中 1 的个数为偶数时，把 GPR[rt] 存到 addr；为奇数时，存到 addr ^ 4（同一对相邻字中的另一个字）。

### 伪代码

```text
addr = GPR[base] + sign_ext(offset)
if count_ones(GPR[rt]) mod 2 == 0:
    memory[addr] = GPR[rt]
else:
    memory[addr ^ 4] = GPR[rt]
PC = PC + 4
```

### 样例

| addr | GPR[rt] | 1 的个数 | 写到 |
|---|---|---|---|
| `0x00000010` | `0x00000003` | 2 | `0x00000010` |
| `0x00000010` | `0x00000001` | 1 | `0x00000014` |
| `0x00000014` | `0x00000001` | 1 | `0x00000010` |
| `0x00002ffc` | `0x80000000` | 1 | `0x00002ff8` |

输出的写内存地址是实际写入的地址。
