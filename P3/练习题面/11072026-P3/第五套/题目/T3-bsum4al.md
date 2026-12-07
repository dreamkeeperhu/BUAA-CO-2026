# P3 · 11 月 7 日 · 第五套

## 通用约定

- 在本套自己的 `CPU.circ` 上依次加三条指令，保留原有指令。Logisim 2.7.1，单周期，复位 PC 为 `0x3000`。
- 规格同官方 P3：IM 为 ROM，4096×32（12 位地址），对应 `0x3000～0x6fff`；DM 为 RAM，3072×32，地址 `0x0000～0x2fff`，Separate load and store ports；PC、GRF、DM 异步复位，顶层只有 reset。
- 测试程序只使用官方指令 `add, sub, ori, lw, sw, beq, lui, nop` 和本套三条新指令；访存地址字对齐，覆盖到 `0x2ffc`；程序会执行到 `0x6ffc`。
- 访存 offset 按字节，不左移；分支 offset 为字偏移，与 beq 相同。
- 伪代码里右侧的值都取执行前的旧值；没写到的寄存器、内存不改。`||` 表示拼接，左边为高位。
- main 只有一个 1 位 reset 输入、一个 Clock；八个输出从上到下为 `Instr(32), pc(32), RegWrite(1), RegAddr(5), RegData(32), MemWrite(1), MemAddr(32), MemData(32)`。
- RegWrite=0 时 RegAddr/RegData 不作要求；MemWrite=0 时 MemAddr/MemData 不作要求。每题 10 个测试点，只显示 PASS / FAIL / ERROR。

## T3 · bsum4al · 和是 4 的倍数则跳转并链接

```asm
bsum4al rs, rt, offset
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:0 |
|---|---|---|---|---|
| 内容 | 111110 | rs | rt | offset |

rs 与 rt 相加（32 位回绕），若和的低 2 位都是 0，跳转并把 PC+4 写入 $31；否则顺序执行，不写寄存器。

### 伪代码

```text
sum = GPR[rs] + GPR[rt]
if sum[1:0] == 0:
    GPR[31] = PC + 4
    PC = PC + 4 + (sign_ext(offset) << 2)
else:
    PC = PC + 4
```

跳转时 RegWrite=1，RegAddr=31，RegData=PC+4；不跳转时 RegWrite=0。MemWrite=0。

### 样例

| rs | rt | 跳转 |
|---|---|---|
| `0x00000001` | `0x00000003` | 是 |
| `0x00000001` | `0x00000002` | 否 |
| `0x00000000` | `0x00000000` | 是 |
| `0xffffffff` | `0x00000001` | 是 |
| `0x00000006` | `0xffffffff` | 否 |

