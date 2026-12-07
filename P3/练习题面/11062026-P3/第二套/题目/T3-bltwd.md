# P3 · 11 月 6 日 · 第二套

## 通用约定

- 本套三题在自己的 CPU.circ 上依次累加，各套独立，保留原有指令。Logisim 2.7.1，单周期，PC 初值 0x3000，无延迟槽。
- 所有右侧值均为执行前旧值；GPR 即 GRF 中的 32 个寄存器。$0 恒为 0，写入 $0 不改变状态，评测忽略该写事件。
- rs、rt、rd 表示指令中的寄存器编号（0～31）；GPR[rs]、GPR[rt]、GPR[rd] 表示对应寄存器中存放的 32 位数值。NPC 表示下一条指令地址。
- signed(x) 表示将 x 按 32 位补码解释；sign_ext(offset) 表示将 16 位 offset 符号扩展为 32 位；mod 2^32 表示只保留结果的低 32 位；OR 表示按位或；NOT_32 表示对 32 位数的每一位取反。
- 默认 NPC=PC+4；未指定的寄存器和内存不改。不发起寄存器写入时 RegWrite=0；不存储时 MemWrite=0。
- 加减按 32 位回绕；signed 表示 32 位补码。带 offset 字段的分支使用 16 位有符号字偏移；bnegv 的字偏移来自 rt 寄存器。访存地址不额外左移。
- IM 为 4096×32 ROM（12 位字地址）；测试保证访存地址在 0～0xffc 且字对齐，跳转目标合法且对齐。
- main 仅一个 1 位 reset 输入和一个 Clock；八个输出从上到下：Instr(32)、pc(32)、RegWrite(1)、RegAddr(5)、RegData(32)、MemWrite(1)、MemAddr(32)、MemData(32)。
- 写使能为 0 时，对应地址和数据不作要求。每题 10 点，仅显示 PASS / FAIL / ERROR。
- 本套 opcode=111101 的扩展指令按 funct 区分；其他已定义的新指令按 opcode 区分。R 型固定 shamt=00000；未使用字段见各题编码表。测试仅使用编码表规定的合法格式。
- 评测只包含原有指令及本套已定义的新指令；不测试非法编码、未定义指令或非零保留字段的处理。

## T3 · bltwd · 小于分支，否则差值写回

```asm
bltwd rs, rt, offset
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:0 |
|---|---|---|---|---|
| 内容 | 111110 | rs | rt | offset |

### 执行语义

将 rs 和 rt 寄存器中的旧值按 32 位有符号数比较。rs 的值小于 rt 时按 offset 分支，不写寄存器；否则顺序执行，并将“旧 rs 的值减去旧 rt 的值”的结果写回 rt。

```text
NPC = PC + 4
if signed(GPR[rs]) < signed(GPR[rt]):
    NPC = PC + 4 + (sign_ext(offset) << 2)
else:
    GPR[rt] = (GPR[rs] - GPR[rt]) mod 2^32
PC = NPC
```

分支成立时 RegWrite=0；否则 RegWrite=1、RegAddr=rt、RegData=上述结果。MemWrite=0。

### 样例

GPR[rs]=0xffffffff、GPR[rt]=1：有符号 -1<1，分支。GPR[rs]=5、旧 GPR[rt]=3：不分支，rt 写入 2。GPR[rs]=GPR[rt]=5：不分支，rt 写入 0。

