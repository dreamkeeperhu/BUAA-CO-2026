# P3 · 10-28 三题

[查看本套题面](题目/)

| 题 | 指令 | 类型 | 建议时间 |
|---|---|---|---|
| T1 | `absd rd, rs, rt` | R | 15–25 分钟 |
| T2 | `bone rs, rt, label` | B | 30–45 分钟 |
| T3 | `swz rt, offset(base)` | 访存 | 40–55 分钟 |

题面在 `题目/`。

## 作答

- 工作 CPU：`CPU.circ`（复制自 `P3-终版 CPU/CPU.circ`，已有 18 条基础指令）。
- 三题在同一份 `CPU.circ` 上依次完成。

## CPU 接口

- `main` 使用默认外观；唯一输入为 1 位 `reset`；`main` 内含且仅含一个 Clock。
- 输出从上到下：`Instr(32)`、`pc(32)`、`RegWrite(1)`、`RegAddr(5)`、`RegData(32)`、`MemWrite(1)`、`MemAddr(32)`、`MemData(32)`。
- 这些输出必须来自真正送入 GRF / DM 的最终信号。
- 评测按 `gateUndefined = error` 仿真。
