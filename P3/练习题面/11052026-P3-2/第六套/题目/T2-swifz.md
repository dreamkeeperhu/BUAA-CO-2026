# P3 · 11 月 5 日 · 第六套

## 通用约定

- 在本套自己的 `CPU.circ` 上依次加三条指令，保留原有指令。Logisim 2.7.1，单周期，复位 PC 为 `0x3000`。
- IM 为 4096×32 ROM（12 位字地址），不要缩小。DM 地址范围 `0～0xffc`，字对齐。
- 访存 offset 按字节，不左移；分支 offset 为字偏移，与 beq 相同。
- 伪代码里右侧的值都取执行前的旧值；没写到的寄存器、内存不改。
- main 只有一个 1 位 reset 输入、一个 Clock；八个输出从上到下为 `Instr(32), pc(32), RegWrite(1), RegAddr(5), RegData(32), MemWrite(1), MemAddr(32), MemData(32)`。
- RegWrite=0 时 RegAddr/RegData 不作要求；MemWrite=0 时 MemAddr/MemData 不作要求。每题 10 个测试点，只显示 PASS / FAIL / ERROR。

## T2 · swifz · 空位才存

```asm
swifz rt, offset(rs)
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:0 |
|---|---|---|---|---|
| 内容 | 111100 | rs | rt | offset |

若该地址当前内存字为 0，则把 rt 存进去；否则不存。不写寄存器。

### 伪代码

```text
addr = GPR[rs] + sign_ext(offset)
if Memory[addr] == 0:
    Memory[addr] = GPR[rt]
PC = PC + 4
```

存储时 MemWrite=1，MemAddr=addr，MemData=rt；不存时 MemWrite=0。RegWrite=0。

### 样例

内存字记为 m。

| m | rt | 写回内存 |
|---|---|---|
| `0x00000000` | `0x00000005` | `0x00000005` |
| `0x00000000` | `0x00000000` | `0x00000000` |
| `0x00000001` | `0x00000005` | 不写 |
| `0xffffffff` | `0x00001234` | 不写 |
| `0x00000000` | `0xffffffff` | `0xffffffff` |

