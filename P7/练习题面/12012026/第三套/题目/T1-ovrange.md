# P7 · 12 月 1 日 · 第三套（上午加练）

## 通用约定

- 在你自己的 P7 CPU 上加本题功能（文件夹 `CPU`，拷自你的课下提交），原有功能全部保留。
- 规格同官方 P7：顶层 `mips` 的端口与官方 tb 一致，IM、DM 在 tb 里，同步复位；复位 PC 为 `0x3000`，异常和中断的入口为 `0x4180`；SR、Cause、EPC 是 CP0 的 12、13、14 号寄存器，受理规则同课下。
- 输出同官方 P7 tb：写寄存器 `%d@%h: $%d <= %h`，写内存 `%d@%h: *%h <= %h`（`sb`、`sh` 打印合并后的整个字）。时间不比较；写 `$0` 的输出不比较；寄存器写、内存写各自按先后顺序比较。
- 测试程序用官方 P7 指令（`add, sub, and, or, slt, sltu, lui, addi, andi, ori, lb, lh, lw, sb, sh, sw, mult, multu, div, divu, mfhi, mflo, mthi, mtlo, beq, bne, jal, jr, mfc0, mtc0, eret, syscall, nop`）和本题新增的内容。`0x4180` 处有异常处理程序：它把 Cause、EPC 等读出来写进寄存器和内存，处理完再返回。
  - 课下要求的各种异常都会出现。外部中断同官方 tb：宏观 PC 第一次等于某个地址时拉高 `interrupt`，处理程序写 `0x7f20` 后撤下。测试不用 Timer 中断。
- 伪代码里 PC 指本条指令的地址，右侧的值都取本条指令执行前的旧值；没写到的寄存器、内存不改。
- 只显示 PASS / FAIL / TLE / ERROR。不卡周期：TLE 只表示在很宽的周期上限内没跑完（多半是卡死或死循环）。
- 上传 `CPU` 文件夹里的全部 `.v`。

## T1 · ovrange · 由 CP0 的 RgCtrl、RgLow、RgHigh 给 add、addi、sub 加结果范围检查

本题不加新指令（ovrange 只是题名），只改 `add`、`addi`、`sub` 的溢出异常规则：打开检查时，用"结果是否落在 [RgLow, RgHigh] 里"**代替**课下的"有符号溢出就报 Ov"；不打开时仍按课下。

### 新增 CP0 寄存器

| 编号 | 名字 | 位 | 复位值 | 读写 |
|---|---|---|---|---|
| 18 | RgCtrl | 32 位。bit0：检查 `add`、`addi`；bit1：检查 `sub`；其余位不起作用 | `0x00000000` | `mfc0`、`mtc0` 读写全部 32 位 |
| 19 | RgLow | 32 位，按**有符号数**解释的下界 | `0x80000000` | `mfc0`、`mtc0` 读写全部 32 位 |
| 20 | RgHigh | 32 位，按**有符号数**解释的上界 | `0x7fffffff` | `mfc0`、`mtc0` 读写全部 32 位 |

### 描述

- 本条指令的类别开关（`add`、`addi` 看 RgCtrl[0]，`sub` 看 RgCtrl[1]）为 1 时**检查**：
  - 先算出运算的**精确结果**（33 位有符号数，不截断，所以普通溢出时它不等于低 32 位）；
  - 精确结果小于 RgLow，或大于 RgHigh（三者都按有符号数比较），就产生整数溢出异常 Ov（ExcCode 为 12），本条指令不写 GPR；
  - 否则把低 32 位结果写入目的寄存器（`add`、`sub` 写 rd，`addi` 写 rt）。
- 类别开关为 0 时**不检查**：和课下完全一样，发生 32 位有符号溢出就报 Ov，不写 GPR；否则照常写回。
- RgLow 大于 RgHigh 时，所有被检查的指令都报 Ov。
- 本题不改变 `lw`、`lh`、`lb`、`sw`、`sh`、`sb` 计算地址时的溢出，仍按课下报 AdEL、AdES。

### 伪代码

```verilog
a = GPR[rs];
b = is_addi ? {{16{imm16[15]}}, imm16} : GPR[rt];
exact = is_sub ? {a[31], a} - {b[31], b}                     // 33 位精确结果
               : {a[31], a} + {b[31], b};
check = ((is_add || is_addi) && RgCtrl[0]) || (is_sub && RgCtrl[1]);
if (check)
    ov = $signed(exact) < $signed({RgLow[31],  RgLow})       // 33 位有符号比较
      || $signed(exact) > $signed({RgHigh[31], RgHigh});
else
    ov = (exact[32] != exact[31]);                           // 课下的普通溢出
if (ov)
    ExcCode = 12;                                            // 产生 Ov 异常，本条不写 GPR
else
    GPR[is_addi ? rt : rd] = exact[31:0];
PC = PC + 4
```

### 样例

| RgCtrl | RgLow | RgHigh | 指令 | 操作数 | 结果 |
|---|---|---|---|---|---|
| `0x0` | 复位值 | 复位值 | `add` | `0x7fffffff` + `0x00000001` | 不检查，按课下：普通溢出，报 Ov |
| `0x1` | `0xfffffff6`（−10） | `0x00000064`（100） | `addi` | `0x00000005` + 立即数 `0xffec`（−20） | 精确结果 −15 < −10，报 Ov，GPR[rt] 不变 |
| `0x1` | `0xfffffff6`（−10） | `0x00000064`（100） | `sub` | `0x00000000` − `0x7fffffff` | RgCtrl[1] 为 0，不检查；没有普通溢出，GPR[rd] = `0x80000001` |
| `0x2` | 复位值 | 复位值 | `sub` | `0x80000000` − `0x00000001` | 检查：精确结果 −2147483649 < RgLow（−2147483648），报 Ov |
| `0x1` | `0x00000000` | `0x7fffffff` | `add` | `0x00000003` + `0xfffffffd` | 精确结果 0，在范围内，GPR[rd] = `0x00000000` |
