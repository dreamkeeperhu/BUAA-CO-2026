# P3 第二组 · 原创加指令三题

[查看本套题面](题目/)

这是继 `10272026/P3-2025-aligned-原创三题` 之后的第二组练习，仍是三条原创指令，不是课程原题。

三条指令依次覆盖 R 型、B 型和访存类，难度与第一组相近：

| 题 | 指令 | 类型 | 主要考点 | 建议时间 |
|---|---|---|---|---|
| T1 | `avgur rd, rs, rt` | R | 33 位无符号加法、向上取整、写回 | 15–25 分钟 |
| T2 | `bbs rs, rt, label` | B | 寄存器位号、变量移位、条件 NPC | 30–45 分钟 |
| T3 | `xchg rt, offset(base)` | I/访存 | DM 读改写与 GRF 写回同拍、别名 | 40–55 分钟 |

## 工作文件

- 工作 CPU：`CPU.circ`，复制自 `10272026-P3/CPU.circ`，已经包含第一组的 `minu`、`bgeual`、`sbor`，基线 `B1` 可通过。
- 题面：`题目/T1-avgur.md`、`题目/T2-bbs.md`、`题目/T3-xchg.md`。
- 建议在同一份 `CPU.circ` 上依次实现 T1、T2、T3；每完成一题都回跑基线。

## CPU 接口

提交文件为单个 `CPU.circ`，必须满足：

- `main` 使用默认子电路外观；
- 唯一输入为 1 位 `reset`；
- `main` 内含且仅含一个 Clock；
- 输出从上到下严格为：

```text
Instr(32)
pc(32)
RegWrite(1)
RegAddr(5)
RegData(32)
MemWrite(1)
MemAddr(32)
MemData(32)
```

上述写入口必须来自真正送入 GRF/DM 的最终信号，不能只输出给观测量。

## 基线

新增指令前，以下现有指令应通过：

```text
addu subu ori lui sll lw sw beq bne j jal jalr jr addiu
```

本套题只使用这些基线指令搭建数据和可观察结果，不要求额外的字节/半字访存指令。

## 编码速查

| 指令 | opcode | 编码布局 |
|---|---|---|
| `avgur` | `0x3a` | `111010 sssss ttttt fffff 00000 000000` |
| `bbs` | `0x3b` | `111011 sssss ttttt iiiiiiiiiiiiiiii` |
| `xchg` | `0x3c` | `111100 sssss ttttt iiiiiiiiiiiiiiii` |

三条 opcode 与第一组的 `0x3d/0x3e/0x3f` 不冲突。
