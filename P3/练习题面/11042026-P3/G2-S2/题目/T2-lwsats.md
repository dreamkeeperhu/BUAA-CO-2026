# P3 · 第 2 组第 2 套

## 通用约定

本套三题在本目录的 `CPU.circ` 上累加实现，保留原有指令。底板未实现本套新指令。

- Logisim 2.7.1；单周期，无延迟槽。reset 后 PC=0x00003000。所有源值、地址、条件和掩码均取执行前状态，源与目的寄存器可重合。
- `A=GPR[rs]`，`B=GPR[rt]`，`T` 也表示旧 GPR[rt]；GPR[0] 恒为零，对 $0 的写入丢弃，其他副作用照常执行。
- 普通加减、左移和 PC 运算按 32 位回绕；仅明确要求饱和或 33 位运算时例外。signed32 表示 32 位补码解释。
- IM 是 **4096×32 ROM，地址宽度 12 位**。取址为 `((PC-0x3000)>>2)`，有效字节地址为 **0x3000～0x6ffc**；0x6fff 为末字节。底板已核对 ROM 与取址分线器，不要缩回 10 位。
- DM 至少支持 0x00000000～0x00000ffc 的字访问。访存测试保证 EA 位于该范围且 4 字节对齐，不考查异常；寄存器与 DM 复位清零。
- main 保留一个 1 位 reset 输入、一个 Clock；八个输出从上到下为 Instr(32)、pc(32)、RegWrite(1)、RegAddr(5)、RegData(32)、MemWrite(1)、MemAddr(32)、MemData(32)，须接最终写入口。
- `RegWrite=0` 时 RegAddr/RegData 无要求，`MemWrite=0` 时 MemAddr/MemData 无要求；有写入时必须输出完整地址、最终数据。只读内存不算 MemWrite。
- 编码为本套自定义，普通 MARS 不识别。未列出的保留编码不在考查范围。每题单独测评，只显示各测试点 PASS / FAIL / ERROR。
- 伪代码约定：右侧一律读执行前的值；`concat` 从左到右为高位到低位；`>>logical` 为逻辑右移（高位补 0）；`popcount` 为 1 的个数；32 位赋值取低 32 位。**伪代码里没有写出的寄存器写、DM 写都不发生。**

## T2 · lwsats · 饱和累加加载

```asm
lwsats rt, offset(rs)
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:0 |
|---|---|---|---|---|
| 内容 | 111100 | rs | rt | offset |

opcode=0x3c。offset 为 16 位补码，按字节偏移（**不左移 2 位**）。

记 EA=GPR[rs]+offset，m 为 EA 处执行前的字，T 为旧 GPR[rt]。按补码解释 m、T，用至少 33 位计算其和。大于 2147483647 时结果为 0x7fffffff，小于 -2147483648 时结果为 0x80000000，否则取和的 32 位补码；向 rt 写结果。不写 DM。

### 指令语义（伪代码）

```text
EA = GPR[rs] + sign_extend_16_to_32(offset)
m = MemoryWord[EA]
T = GPR[rt]
sum = signed32(m) + signed32(T)          // 精确整数和，不回绕
if sum > 2147483647:
    GPR[rt] = 0x7fffffff
else if sum < -2147483648:
    GPR[rt] = 0x80000000
else:
    GPR[rt] = sum[31:0]
NPC = PC + 4
```

每次执行都写 rt：RegWrite=1，RegAddr=rt，RegData 为结果（rt=0 时可在最终写口屏蔽）；MemWrite=0。

### 样例

各行独立执行，均取 GPR[rs]=0x104、offset=-4，故 EA=0x100。

| m | 旧 GPR[rt] | 写入目标 | 写入值 |
|---|---|---|---|
| 0x00000000 | 0x00000000 | rt | 0x00000000 |
| 0x80000001 | 0x00000000 | rt | 0x80000001 |
| 0x12345678 | 0x0000ab02 | rt | 0x1235017a |
| 0x7fffffff | 0x00000001 | rt | 0x7fffffff |
| 0xffffffff | 0x80000023 | rt | 0x80000022 |

