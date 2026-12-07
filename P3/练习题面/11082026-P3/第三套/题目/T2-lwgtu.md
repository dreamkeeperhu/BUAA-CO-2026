# P3 · 11 月 8 日 · 第三套

## 通用约定

- 在本套自己的 `CPU.circ` 上依次加三条指令，保留原有指令。Logisim 2.7.1，单周期，复位 PC 为 `0x3000`。
- 规格同官方 P3：IM 为 ROM，4096×32（12 位地址），对应 `0x3000～0x6fff`；DM 为 RAM，3072×32，地址 `0x0000～0x2fff`，Separate load and store ports；PC、GRF、DM 异步复位，顶层只有 reset。
- 测试程序只使用官方指令 `add, sub, ori, lw, sw, beq, lui, nop` 和本套三条新指令；访存地址字对齐，覆盖到 `0x2ffc`；程序会执行到 `0x6ffc`。
- 访存 offset 按字节，不左移；分支 offset 为字偏移，与 beq 相同。
- 伪代码里右侧的值都取执行前的旧值；没写到的寄存器、内存不改。`||` 表示拼接，左边为高位。
- main 只有一个 1 位 reset 输入、一个 Clock；八个输出从上到下为 `Instr(32), pc(32), RegWrite(1), RegAddr(5), RegData(32), MemWrite(1), MemAddr(32), MemData(32)`。
- RegWrite=0 时 RegAddr/RegData 不作要求；MemWrite=0 时 MemAddr/MemData 不作要求。每题 10 个测试点，只显示 PASS / FAIL / ERROR。

## T2 · lwgtu · 内存字更大才加载

```asm
lwgtu rt, offset(rs)
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:0 |
|---|---|---|---|---|
| 内容 | 111100 | rs | rt | offset |

把内存字与 rt 按无符号数比较；内存字大于 rt 时写入 rt，否则什么都不写。

### 伪代码

```text
addr = GPR[rs] + sign_ext(offset)
if Memory[addr] > GPR[rt]:      (无符号)
    GPR[rt] = Memory[addr]
PC = PC + 4
```

写入时 RegWrite=1，RegAddr=rt，RegData 为内存字；不写时 RegWrite=0。MemWrite=0。

### 样例

内存字记为 m。

| m | rt | 写入 rt |
|---|---|---|
| `0x00000005` | `0x00000003` | `0x00000005` |
| `0x00000003` | `0x00000005` | 不写 |
| `0x00000007` | `0x00000007` | 不写 |
| `0xffffffff` | `0x00000000` | `0xffffffff` |
| `0x80000000` | `0x7fffffff` | `0x80000000` |

