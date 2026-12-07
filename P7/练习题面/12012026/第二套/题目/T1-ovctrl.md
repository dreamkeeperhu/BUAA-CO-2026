# P7 · 12 月 1 日 · 第二套（上午）

## 通用约定

- 在你自己的 P7 CPU 上加本题功能（文件夹 `CPU`，拷自你的课下提交），原有功能全部保留。
- 规格同官方 P7：顶层 `mips` 的端口与官方 tb 一致，IM、DM 在 tb 里，同步复位；复位 PC 为 `0x3000`，异常和中断的入口为 `0x4180`；SR、Cause、EPC 是 CP0 的 12、13、14 号寄存器，受理规则同课下。
- 输出同官方 P7 tb：写寄存器 `%d@%h: $%d <= %h`，写内存 `%d@%h: *%h <= %h`（`sb`、`sh` 打印合并后的整个字）。时间不比较；写 `$0` 的输出不比较；寄存器写、内存写各自按先后顺序比较。
- 测试程序用官方 P7 指令（`add, sub, and, or, slt, sltu, lui, addi, andi, ori, lb, lh, lw, sb, sh, sw, mult, multu, div, divu, mfhi, mflo, mthi, mtlo, beq, bne, jal, jr, mfc0, mtc0, eret, syscall, nop`）和本题新增的内容。`0x4180` 处有异常处理程序：它把 Cause、EPC 等读出来写进寄存器和内存，处理完再返回。
  - 课下要求的各种异常都会出现。外部中断同官方 tb：宏观 PC 第一次等于某个地址时拉高 `interrupt`，处理程序写 `0x7f20` 后撤下。测试不用 Timer 中断。
- 伪代码里 PC 指本条指令的地址，右侧的值都取本条指令执行前的旧值；没写到的寄存器、内存不改。
- 只显示 PASS / FAIL / TLE / ERROR。不卡周期：TLE 只表示在很宽的周期上限内没跑完（多半是卡死或死循环）。
- 上传 `CPU` 文件夹里的全部 `.v`。

## T1 · ovctrl · 由 CP0 的 OvCtrl、OvBound 决定 add、addi、sub 是否报整数溢出

本题不加新指令（ovctrl 只是题名），只改 `add`、`addi`、`sub` 的溢出异常规则：课下的"有符号溢出就报 Ov"换成下面这种可控制的检测。

### 新增 CP0 寄存器

| 编号 | 名字 | 位 | 复位值 | 读写 |
|---|---|---|---|---|
| 18 | OvCtrl | 32 位。bit0：检测总开关；bit1：检测 `add`、`addi`；bit2：检测 `sub`；其余位不起作用 | 0 | `mfc0`、`mtc0` 读写全部 32 位 |
| 19 | OvBound | [15:0] 为 16 位无符号阈值，[31:16] 恒为 0 | 0 | `mtc0` 只保存写入值的低 16 位；`mfc0` 读出时高 16 位为 0 |

### 描述

- 只有 OvCtrl[0] 和本条指令的类别开关（`add`、`addi` 看 OvCtrl[1]，`sub` 看 OvCtrl[2]）都为 1 时才检测。检测时下面两个条件任一成立，就产生整数溢出异常 Ov（ExcCode 为 12），本条指令不写 GPR：
  - 发生普通的 32 位有符号溢出；
  - 低 32 位结果按补码解释的绝对值严格大于 OvBound[15:0]。
- 不检测，或检测了但两个条件都不成立时，把低 32 位结果照常写入目的寄存器（`add`、`sub` 写 rd，`addi` 写 rt），即使发生了普通溢出也照写。
- 本题不改变 `lw`、`lh`、`lb`、`sw`、`sh`、`sb` 计算地址时的溢出，仍按课下报 AdEL、AdES。
- `mtc0` 写 19 号时只保存写入值的低 16 位，`mfc0` 读 19 号时高 16 位为 0。测试保证写入 OvBound 的低 16 位不大于 `0x7fff`。

### 伪代码

```verilog
a = GPR[rs];
b = is_addi ? {{16{imm16[15]}}, imm16} : GPR[rt];
result = is_sub ? a - b : a + b;                              // 32 位
if (is_sub)
    normal_overflow = (a[31] != b[31]) && (result[31] != a[31]);
else
    normal_overflow = (a[31] == b[31]) && (result[31] != a[31]);
magnitude = result[31] ? (~result + 32'd1) : result;          // 32 位
enable_check = OvCtrl[0]
            && (((is_add || is_addi) && OvCtrl[1])
                || (is_sub && OvCtrl[2]));
if (enable_check && (normal_overflow || magnitude > {16'b0, OvBound[15:0]}))
    ExcCode = 12;                                             // 产生 Ov 异常，本条不写 GPR
else
    GPR[is_addi ? rt : rd] = result;
PC = PC + 4
```

### 样例

| OvCtrl | OvBound | 指令 | 操作数 | 结果 |
|---|---|---|---|---|
| `0x00000000` | `0x0000` | `add` | `0x7fffffff` + `0x00000001` | 不检测，GPR[rd] = `0x80000000` |
| `0x00000003` | `0x000a` | `addi` | `0xfffffff0` + 立即数 `0x0005` | 结果 −11，绝对值 11 大于 10，报 Ov，GPR[rt] 不变 |
| `0x00000003` | `0x000a` | `sub` | `0x00000000` − `0x7fffffff` | OvCtrl[2] 为 0，不检测，GPR[rd] = `0x80000001` |
