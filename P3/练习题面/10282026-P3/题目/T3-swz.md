# T3 · swz

增加一条**内存为零才存储**的指令，并把是否存储成功写回 `rt`。

## 汇编格式

```asm
swz rt, offset(base)
```

## 编码

| 位段 | 31:26 | 25:21 | 20:16 | 15:0 |
|---|---|---|---|---|
| 内容 | `111011` | base | rt | offset |

opcode 为 `0x3b`。`offset` 为 16 位有符号立即数。

## RTL

```text
addr = GPR[base] + sign_extend(offset)
if (MemoryWord[addr] == 0) {
    MemoryWord[addr] = GPR[rt]
    GPR[rt] = 1
} else {
    GPR[rt] = 0
}
NPC = PC + 4
```

## 规则

1. 无论是否存储，`rt` 都会被写一次（成功写 1，失败写 0）。
2. 只有内存原值为 0 时才写内存；失败时 `MemWrite` 必须为 0。
3. 写入内存的是 `GPR[rt]` 的旧值。
4. `base` 与 `rt` 可以是同一个寄存器，地址和存入的数据都使用写回前的旧值。
5. `rt` 为 `$0` 时，内存按规则照常判断和写入，`$0` 保持 0。
6. 测试只使用 `0x000` 到 `0xffc` 之间四字节对齐的地址。
7. 无延迟槽，`NPC = PC + 4`。

## 样例

```text
GPR[$9] = 0x00001234
MemoryWord[0x10] = 0x00000000

swz $9, 0x10($0)    →  MemoryWord[0x10] = 0x00001234，$9 = 1
swz $9, 0x10($0)    →  内存不变，$9 = 0
```

```text
GPR[$8] = 0x00000020
MemoryWord[0x20] = 0x00000000

swz $8, 0($8)       →  MemoryWord[0x20] = 0x00000020，$8 = 1
```
