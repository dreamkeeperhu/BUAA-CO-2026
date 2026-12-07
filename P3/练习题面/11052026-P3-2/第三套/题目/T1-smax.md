# P3 · 11 月 5 日 · 第三套

## 通用约定

- 在本套自己的 `CPU.circ` 上依次加三条指令，保留原有指令。Logisim 2.7.1，单周期，复位 PC 为 `0x3000`。
- IM 为 4096×32 ROM（12 位字地址），不要缩小。DM 地址范围 `0～0xffc`，字对齐。
- 访存 offset 按字节，不左移；分支 offset 为字偏移，与 beq 相同。
- 伪代码里右侧的值都取执行前的旧值；没写到的寄存器、内存不改。
- main 只有一个 1 位 reset 输入、一个 Clock；八个输出从上到下为 `Instr(32), pc(32), RegWrite(1), RegAddr(5), RegData(32), MemWrite(1), MemAddr(32), MemData(32)`。
- RegWrite=0 时 RegAddr/RegData 不作要求；MemWrite=0 时 MemAddr/MemData 不作要求。每题 10 个测试点，只显示 PASS / FAIL / ERROR。

## T1 · smax · 有符号最大值

```asm
smax rd, rs, rt
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:11 | 10:6 | 5:0 |
|---|---|---|---|---|---|---|
| 内容 | 111101 | rs | rt | rd | 00000 | 000000 |

把 rs、rt 看作有符号数，较大者写入 rd。

### 伪代码

```text
if signed(GPR[rs]) >= signed(GPR[rt]):
    GPR[rd] = GPR[rs]
else:
    GPR[rd] = GPR[rt]
PC = PC + 4
```

RegWrite=1，RegAddr=rd，RegData 为结果；MemWrite=0。

### 样例

| rs | rt | 写入 rd |
|---|---|---|
| `0x00000001` | `0x00000002` | `0x00000002` |
| `0xffffffff` | `0x00000001` | `0x00000001` |
| `0x80000000` | `0x7fffffff` | `0x7fffffff` |
| `0x00000005` | `0x00000005` | `0x00000005` |
| `0x12345678` | `0x87654321` | `0x12345678` |

