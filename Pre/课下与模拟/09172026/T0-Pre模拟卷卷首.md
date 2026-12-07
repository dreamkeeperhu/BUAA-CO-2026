# Pre 模拟卷 09172026

Pre 上机模拟。三道题按上机真实形态给出：Logisim / Verilog / MIPS 各一道，题面之外没有提示。

| | |
|---|---|
| 时长 | 180 分钟 |
| 题量 | 3 题（三件套各一） |
| 工具 | Logisim 2.7.1 · Icarus Verilog · MARS BUAA_CO |
| 难度 | 对齐上机压轴题 |

## 题目

| 题号 | 题目 | 工具 | 骨架文件 |
|---|---|---|---|
| T1 | [单行方块](#/doc/practice/pre/09172026/T1-单行方块题面.md) | Logisim | `pre/09172026/tetris.circ` |
| T2 | [段合并](#/doc/practice/pre/09172026/T2-段合并题面.md) | Verilog | `pre/09172026/merge.v` |
| T3 | [螺旋矩阵](#/doc/practice/pre/09172026/T3-螺旋矩阵题面.md) | MIPS | `pre/09172026/spiral.asm` |

## 三题通用

- 骨架文件已经放好接口，**名字、位宽、数量都不要改**。
- T1 交 `tetris.circ`，主电路名 `tetris`；子电路可以放在同一个文件里，不要引用外部文件或 JAR 库。
- T2 交 `merge.v`，模块名 `merge`，单文件。
- T3 交 `spiral.asm`，从 `main` 开始，允许伪指令；输入全部用 `syscall 5` 读取，每个整数各占一行。

写完说一声文件名，本机对拍。
