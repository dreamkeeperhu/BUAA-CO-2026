# T3 · xchg

增加一条**原子交换**指令：把内存字与寄存器内容互换。

## 汇编格式

```asm
xchg rt, offset(base)
```

## 编码

| 位段 | 31:26 | 25:21 | 20:16 | 15:0 |
|---|---|---|---|---|
| 内容 | `111100` | base | rt | offset |

opcode 为 `0x3c`。`offset` 为 16 位有符号立即数。

## RTL

```text
addr    = GPR[base] + sign_extend(offset)
old_mem = MemoryWord[addr]
old_reg = GPR[rt]

MemoryWord[addr] = old_reg
GPR[rt]          = old_mem
NPC = PC + 4
```

地址加法按 32 位回绕。本指令**同时**产生一次 DM 写和一次 GRF 写，`RegWrite` 与 `MemWrite` 都必须为 1。

## 规则

1. 地址由 `base` 和符号扩展后的 `offset` 相加得到；`offset` 可以为负。
2. 写入内存的是 `GPR[rt]` 的**旧值**；写回寄存器的是内存的**旧值**。
3. `base` 与 `rt` 可以是同一个寄存器。此时地址和待写入内存的数据都使用交换前的旧值，寄存器最后拿到旧内存值。
4. 写 `$0` 时，内存照常写入，但 `$0` 保持 0。
5. `base` 可以是 `$0`，此时地址就是符号扩展后的 `offset`。
6. 测试只使用 `0x000` 到 `0xffc` 之间四字节对齐的地址。
7. 不实现字节/半字访问，也不做越界或未对齐处理。
8. 无延迟槽，`NPC = PC + 4`。

## 手算示例

交换前：

```text
GPR[$9] = 0x55667788
MemoryWord[0x00000000] = 0x11223344
```

执行：

```asm
xchg $9, 0($0)
```

交换后：

```text
GPR[$9] = 0x11223344
MemoryWord[0x00000000] = 0x55667788
```

再看 `base = rt` 的重合情况：

```text
GPR[$8] = 0x00000100
MemoryWord[0x00000100] = 0xdeadbeef
xchg $8, 0($8)
```

执行后：

```text
GPR[$8] = 0xdeadbeef
MemoryWord[0x00000100] = 0x00000100
```

地址仍按旧的 `$8 = 0x100` 计算；内存拿到旧 `$8`，`$8` 拿到旧内存。

## 实现要点

- DM 的读口和写口在同一拍都被使用：读出的旧值要送到 GRF 的写回端，写口的数据来自 `GPR[rt]` 的旧值。
- 不要先把 `GPR[rt]` 更新再取内存写数据，否则写进内存的会变成旧内存值。
- `RegWrite`、`MemWrite`、写寄存器选择、写回数据选择必须同时给对；只做其中一半会出现“内存换了、寄存器没换”或相反的结果。
- 写 `$0` 时 `RegWrite` 仍可为 1，但 GRF 内部必须丢弃对 0 号寄存器的写入。

汇编测试见 `测试程序/T3-xchg*.asm`。
