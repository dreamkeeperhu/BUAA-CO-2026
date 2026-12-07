# P3 · 11 月 3 日 · 第五套

三题在同一份 CPU 上累加实现，保留原有指令。

## 通用约定

- `GPR[x]` 表示编号 x 的寄存器内容，`rs/rt/rd` 是指令字段中的编号。所有源值使用本条指令执行前的状态，允许源、目的寄存器重合。
- 32 位值按位向量处理；加法和 PC 计算按 32 位回绕。无延迟槽，复位 PC 为 `0x00003000`。
- 向 `$0` 的写入被丢弃；源为 `$0` 时读出 0。题面要求写回时，允许在最终写口统一屏蔽零寄存器；不得据此省略其他操作。
- `offset`/`imm` 是 16 位补码，使用前先符号扩展。
- 测试保证访存地址为字对齐地址，范围 `0x00000000`～`0x00000ffc`；测试保证分支、跳转目标有效。
- Logisim 2.7.1；沿用 starter：main 中一个 1 位 reset 输入、一个 Clock；八个输出从上到下为 `Instr(32), pc(32), RegWrite(1), RegAddr(5), RegData(32), MemWrite(1), MemAddr(32), MemData(32)`。IM 为 4096×32 的 ROM（12 位地址），覆盖 0x3000–0x6FFF。
- 输出须接真正的最终写入口。本套 T2 会写 DM，其余两条执行时 `MemWrite=0`。
- 本套助记符和编码仅在本套生效，普通 MARS 不识别。

## T2 · lwinc

```asm
lwinc rt, offset(rs)
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:0 |
|---|---|---|---|---|
| 内容 | 111100 | rs | rt | offset |

`opcode=0x3c`。

以 `GPR[rs] + offset` 为地址读出一个字写入 rt，同时把该字加 1 后写回同一地址。

```text
addr = GPR[rs] + sign_extend_16_to_32(offset)
m = MemoryWord[addr]
GPR[rt] = m
MemoryWord[addr] = m + 1
NPC = PC + 4
```

每次执行都向 rt 发起写回、向 DM 发起写入，二者在同一周期完成。

### 样例

执行前 `MemoryWord[0x0fc]=0x7fffffff`、`MemoryWord[0x100]=0x00000007`、`MemoryWord[0x104]=0xffffffff`。每行单独执行。

| rs 旧值 | offset | addr | m | rt 结果 | 写回 DM |
|---|---|---|---|---|---|
| `0x00000100` | 0 | `0x100` | `0x00000007` | `0x00000007` | `0x00000008` |
| `0x00000100` | 4 | `0x104` | `0xffffffff` | `0xffffffff` | `0x00000000` |
| `0x00000104` | -8 | `0x0fc` | `0x7fffffff` | `0x7fffffff` | `0x80000000` |
| `0x000000f0` | 16 | `0x100` | `0x00000007` | `0x00000007` | `0x00000008` |
