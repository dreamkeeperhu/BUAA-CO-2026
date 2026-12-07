# P3 · 11 月 5 日 · Final

## 通用约定

- 在本套自己的 `CPU.circ` 上依次加三条指令，保留原有指令。Logisim 2.7.1，单周期，复位 PC 为 `0x3000`。
- IM 为 4096×32 ROM（12 位字地址），不要缩小。DM 地址范围 `0～0xffc`，字对齐。
- 访存 offset 按字节，不左移；分支 offset 为字偏移，与 beq 相同。
- 伪代码里右侧的值都取执行前的旧值；没写到的寄存器、内存不改。
- main 只有一个 1 位 reset 输入、一个 Clock；八个输出从上到下为 `Instr(32), pc(32), RegWrite(1), RegAddr(5), RegData(32), MemWrite(1), MemAddr(32), MemData(32)`。
- RegWrite=0 时 RegAddr/RegData 不作要求；MemWrite=0 时 MemAddr/MemData 不作要求。每题 10 个测试点，只显示 PASS / FAIL / ERROR。

## T1 · hadd · 分半字相加

```asm
hadd rd, rs, rt
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:11 | 10:6 | 5:0 |
|---|---|---|---|---|---|---|
| 内容 | 111101 | rs | rt | rd | 00000 | 000000 |

高 16 位与高 16 位相加、低 16 位与低 16 位相加，各自截取 16 位，拼成一个字写入 rd。低半的进位不传给高半。

### 伪代码

```text
hi = (GPR[rs][31:16] + GPR[rt][31:16]) 取低 16 位
lo = (GPR[rs][15:0] + GPR[rt][15:0]) 取低 16 位
GPR[rd] = hi || lo
PC = PC + 4
```

RegWrite=1，RegAddr=rd，RegData 为结果；MemWrite=0。

### 样例

| rs | rt | 写入 rd |
|---|---|---|
| `0x00010002` | `0x00030004` | `0x00040006` |
| `0x0000ffff` | `0x00000001` | `0x00000000` |
| `0xffff0000` | `0x00010000` | `0x00000000` |
| `0xffffffff` | `0xffffffff` | `0xfffefffe` |
| `0x12345678` | `0x11111111` | `0x23456789` |

