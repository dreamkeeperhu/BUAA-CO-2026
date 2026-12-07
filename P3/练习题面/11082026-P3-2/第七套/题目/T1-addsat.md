# P3 · 11 月 8 日 · 第七套（加难）

## 通用约定

- 在本套自己的 `CPU.circ` 上依次加三条指令，保留原有指令。Logisim 2.7.1，单周期，复位 PC 为 `0x3000`。
- 规格同官方 P3：IM 为 ROM，4096×32（12 位地址），对应 `0x3000～0x6fff`；DM 为 RAM，3072×32，地址 `0x0000～0x2fff`，Separate load and store ports；PC、GRF、DM 异步复位，顶层只有 reset。
- 测试程序只使用官方指令 `add, sub, ori, lw, sw, beq, lui, nop` 和本套三条新指令；访存地址字对齐，覆盖到 `0x2ffc`；程序会执行到 `0x6ffc`。
- 访存 offset 按字节，不左移；分支 offset 为字偏移，与 beq 相同。
- 伪代码里右侧的值都取执行前的旧值；没写到的寄存器、内存不改。`||` 表示拼接，左边为高位。
- main 只有一个 1 位 reset 输入、一个 Clock；八个输出从上到下为 `Instr(32), pc(32), RegWrite(1), RegAddr(5), RegData(32), MemWrite(1), MemAddr(32), MemData(32)`。
- RegWrite=0 时 RegAddr/RegData 不作要求；MemWrite=0 时 MemAddr/MemData 不作要求。每题 10 个测试点，只显示 PASS / FAIL / ERROR。

## T1 · addsat · 有符号饱和加

```asm
addsat rd, rs, rt
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:11 | 10:6 | 5:0 |
|---|---|---|---|---|---|---|
| 内容 | 111101 | rs | rt | rd | 00000 | 000000 |

rs、rt 按有符号数相加。不溢出时 rd 写和；正溢出时 rd 写 0x7fffffff，负溢出时 rd 写 0x80000000。

### 伪代码

```text
sum = GPR[rs] + GPR[rt]          (32 位回绕)
if GPR[rs][31] == GPR[rt][31] and sum[31] != GPR[rs][31]:     (溢出)
    if GPR[rs][31] == 0:
        GPR[rd] = 0x7fffffff
    else:
        GPR[rd] = 0x80000000
else:
    GPR[rd] = sum
PC = PC + 4
```

RegWrite=1，RegAddr=rd，RegData 为结果；MemWrite=0。

### 样例

| rs | rt | 写入 rd |
|---|---|---|
| `0x00000001` | `0x00000002` | `0x00000003` |
| `0x7fffffff` | `0x00000001` | `0x7fffffff` |
| `0x80000000` | `0xffffffff` | `0x80000000` |
| `0x7fffffff` | `0x7fffffff` | `0x7fffffff` |
| `0x80000000` | `0x80000000` | `0x80000000` |
| `0x7fffffff` | `0x80000000` | `0xffffffff` |
| `0xc0000000` | `0xbfffffff` | `0x80000000` |

