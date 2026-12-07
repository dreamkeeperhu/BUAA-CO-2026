# T3 · swmax

增加一条**取较大值存储**的指令：只有新值比内存原值大时才写入内存。

## 汇编格式

```asm
swmax rt, offset(base)
```

## 编码

| 位段 | 31:26 | 25:21 | 20:16 | 15:0 |
|---|---|---|---|---|
| 内容 | `111110` | base | rt | offset |

opcode 为 `0x3e`。`offset` 为 16 位有符号立即数。

## RTL

```text
addr = GPR[base] + sign_extend(offset)
if (unsigned(GPR[rt]) > unsigned(MemoryWord[addr]))
    MemoryWord[addr] = GPR[rt]
NPC = PC + 4
```

## 规则

1. `GPR[rt]` 与 `MemoryWord[addr]` 按 32 位**无符号**数比较。
2. 只有 `GPR[rt]` 严格大于内存原值时才写内存；否则不写内存，`MemWrite` 必须为 0。
3. 不写任何寄存器。
4. `base` 与 `rt` 可以是同一个寄存器。
5. `rt` 为 `$0` 时按值 0 参与比较。
6. 测试只使用 `0x000` 到 `0xffc` 之间四字节对齐的地址。
7. 无延迟槽，`NPC = PC + 4`。

## 样例

```text
GPR[$9] = 0x00001234
MemoryWord[0x10] = 0x00001000

swmax $9, 0x10($0)    →  MemoryWord[0x10] = 0x00001234
swmax $9, 0x10($0)    →  内存不变
```

```text
GPR[$8] = 0x80000000
MemoryWord[0x20] = 0x7fffffff

swmax $8, 0x20($0)    →  MemoryWord[0x20] = 0x80000000
```

```text
GPR[$8] = 0x00000040
MemoryWord[0x40] = 0x00000000

swmax $8, 0($8)       →  MemoryWord[0x40] = 0x00000040
```
