# P3 · 第 3 组第 3 套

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

## T1 · bextz · 可变宽位段抽取

```asm
bextz rd, rs, rt
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:11 | 10:6 | 5:0 |
|---|---|---|---|---|---|---|
| 内容 | 111101 | rs | rt | rd | 00000 | 000000 |

opcode=0x3d，funct=0，shamt=0。

令 p=B[4:0]，n=unsigned(B[9:5])+1。先将 A 逻辑右移 p 位，再保留低 n 位并零扩展写入 rd。n=32 时掩码为 0xffffffff；超出原 A 的高位补 0。B[31:10] 忽略。

### 指令语义（伪代码）

```text
a = GPR[rs]
b = GPR[rt]
p = unsigned(b[4:0])
n = unsigned(b[9:5]) + 1          // 1..32
x = a >>logical p
if n == 32:
    GPR[rd] = x
else:
    GPR[rd] = x AND (2^n - 1)
NPC = PC + 4
```

每次执行都写 rd：RegWrite=1，RegAddr=rd，RegData 为结果（rd=0 时可在最终写口屏蔽）；MemWrite=0。

### 样例

| A | B | 写入 rd 的值 |
|---|---|---|
| 0x00000000 | 0x00000000 | 0x00000000 |
| 0xffffffff | 0x00000000 | 0x00000001 |
| 0x80000000 | 0x00000001 | 0x00000000 |
| 0x12345678 | 0xa5a50123 | 0x000002cf |
| 0x7fffffff | 0x01020304 | 0x01ffffff |

