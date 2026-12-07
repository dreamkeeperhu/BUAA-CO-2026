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

## T1 · run1 · 异或结果的最长连续 1

```asm
run1 rd, rs, rt
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:11 | 10:6 | 5:0 |
|---|---|---|---|---|---|---|
| 内容 | 111101 | rs | rt | rd | 00000 | 000000 |

opcode=0x3d，funct=0，shamt=0。

先计算两个源寄存器的按位异或，求结果中最长连续 1 段的长度（0～32），零扩展写入 rd。只在 32 位内部计数，bit31 与 bit0 不相邻。

### 指令语义（伪代码）

```text
x = GPR[rs] XOR GPR[rt]
current = 0
longest = 0
for i = 0 to 31:
    if x[i] == 1:
        current = current + 1
        if current > longest:
            longest = current
    else:
        current = 0
GPR[rd] = zero_extend_to_32(longest)
NPC = PC + 4
```

每次向 rd 发起写回；rd=0 时写入丢弃。RegWrite=1（允许最终写口屏蔽 rd=0），RegAddr=rd，RegData 为结果；MemWrite=0。

### 样例

| 旧 rs | 旧 rt | 写入 rd |
|---|---|---|
| `0x00000000` | `0x00000000` | `0x00000000` |
| `0xffffffff` | `0x00000000` | `0x00000020` |
| `0x80000001` | `0x00000000` | `0x00000001` |
| `0x00ff0fff` | `0x00000000` | `0x0000000c` |
| `0xaaaaaaaa` | `0x55555555` | `0x00000020` |

