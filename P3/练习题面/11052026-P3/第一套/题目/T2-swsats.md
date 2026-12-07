# P3 · 11 月 5 日 · 第一套

## 通用约定

- 三题在本套自己的 `CPU.circ` 上累加实现，保留底板原有指令；两套互相独立。难度为中上，沿用前一日的位运算、访存扩展和分支组合。
- Logisim 2.7.1，单周期、无延迟槽；复位 PC 为 `0x3000`。所有右侧源值、条件、地址和掩码都取执行前状态，源/目的寄存器允许重合。
- `$0` 恒为 0，向 `$0` 的写回丢弃；其他副作用照常发生。
- IM 为 **4096×32 ROM，12 位字地址**。索引为 `(PC-0x3000)>>2`，有效指令地址 `0x3000～0x6ffc`。底板取址分线器也为 12 位，不要缩小 IM。
- 访存 offset 是 16 位补码，**按字节偏移，不左移 2 位**。EA 按 32 位回绕。测试保证 EA 为 `0～0xffc` 的字对齐地址；不考查异常，复位寄存器及 DM 为 0。
- 分支 offset 为 16 位补码字偏移，`offset=(label-(PC+4))/4`。测试保证跳转目标有效；PC 运算按 32 位回绕。
- `signed32(x)` 表示 32 位补码整数；`unsigned(x)` 表示位段的无符号值；`popcount(x)` 为 1 的个数；`NOT_32(x)` 仅反转 32 位；`low_32_bits(x)` 取整数的低 32 位补码。所有 32 位赋值截取低 32 位，明确写“精确整数和”的运算例外。
- 伪代码中未写出的寄存器写和内存写均不发生。代码块中的 `<`、`>`、`<=` 和换行是原样文本，不使用公式或 HTML。
- main 只有一个 1 位 reset 输入、一个 Clock；八个输出从上到下为 `Instr(32), pc(32), RegWrite(1), RegAddr(5), RegData(32), MemWrite(1), MemAddr(32), MemData(32)`，连接最终写入口。
- RegWrite=0 时 RegAddr/RegData 不作要求；MemWrite=0 时 MemAddr/MemData 不作要求。每题单独测评，只显示测试点 PASS / FAIL / ERROR。
- 编码仅在本套内有效，普通 MARS 不识别；保留编码不考查。

## T2 · swsats · 有符号饱和读改写存储

```asm
swsats rt, offset(rs)
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:0 |
|---|---|---|---|---|
| 内容 | 111100 | rs | rt | offset |

opcode=0x3c。

把内存旧字与 rt 旧值解释为补码，求精确整数和，饱和到 32 位有符号范围后写回原地址。与普通 sw 不同，本指令需要先读内存；不写任何寄存器。

### 指令语义（伪代码）

```text
EA = GPR[rs] + sign_extend_16_to_32(offset)
m = MemoryWord[EA]
t = GPR[rt]
sum = signed32(m) + signed32(t)    // 精确整数和，不回绕
if sum > 2147483647:
    y = 0x7fffffff
else if sum < -2147483648:
    y = 0x80000000
else:
    y = low_32_bits(sum)
MemoryWord[EA] = y
NPC = PC + 4
```

每次执行均发起完整字存储，即使结果等于旧 m 也要写。MemWrite=1，MemAddr=EA，MemData=y；RegWrite=0。rt=0 仍执行存储；rt=rs 时地址和加数均取该寄存器旧值。

### 样例

各行是独立初态，旧 rs=0x104、offset=-4，故 EA=0x100。

| m | 旧 rt | 写入目标 | 写入值 |
|---|---|---|---|
| `0x00000000` | `0x00000001` | DM[0x100] | `0x00000001` |
| `0x7fffffff` | `0x00000001` | DM[0x100] | `0x7fffffff` |
| `0x80000000` | `0xffffffff` | DM[0x100] | `0x80000000` |
| `0xffffffff` | `0x00000001` | DM[0x100] | `0x00000000` |
| `0x80000000` | `0x7fffffff` | DM[0x100] | `0xffffffff` |

