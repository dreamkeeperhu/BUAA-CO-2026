# P7 · 12 月 1 日 · 第一套（上午）

## 通用约定

- 在你自己的 P7 CPU 上加本题功能（文件夹 `CPU`，拷自你的课下提交），原有功能全部保留。
- 规格同官方 P7：顶层 `mips` 的端口与官方 tb 一致，IM、DM 在 tb 里，同步复位；复位 PC 为 `0x3000`，异常和中断的入口为 `0x4180`；SR、Cause、EPC 是 CP0 的 12、13、14 号寄存器，受理规则同课下。
- 输出同官方 P7 tb：写寄存器 `%d@%h: $%d <= %h`，写内存 `%d@%h: *%h <= %h`（`sb`、`sh` 打印合并后的整个字）。时间不比较；写 `$0` 的输出不比较；寄存器写、内存写各自按先后顺序比较。
- 测试程序用官方 P7 指令（`add, sub, and, or, slt, sltu, lui, addi, andi, ori, lb, lh, lw, sb, sh, sw, mult, multu, div, divu, mfhi, mflo, mthi, mtlo, beq, bne, jal, jr, mfc0, mtc0, eret, syscall, nop`）和本题新增的内容。`0x4180` 处有异常处理程序：它把 Cause、EPC 等读出来写进寄存器和内存，处理完再返回。
  - 课下要求的各种异常都会出现。外部中断同官方 tb：宏观 PC 第一次等于某个地址时拉高 `interrupt`，处理程序写 `0x7f20` 后撤下。测试不用 Timer 中断。
- 伪代码里 PC 指本条指令的地址，右侧的值都取本条指令执行前的旧值；没写到的寄存器、内存不改。
- 只显示 PASS / FAIL / TLE / ERROR。不卡周期：TLE 只表示在很宽的周期上限内没跑完（多半是卡死或死循环）。
  - 本题 28 个测试点。
- 上传 `CPU` 文件夹里的全部 `.v`。

## T1 · tltiu · GPR[rs] 按无符号数小于符号扩展后的立即数时产生 Trap 异常

```asm
tltiu rs, immediate
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:0 |
|---|---|---|---|---|
| 内容 | 000001 | rs | 01011 | immediate |

将 16 位立即数符号扩展到 32 位，再与 GPR[rs] 按 32 位无符号数比较。GPR[rs] 小于扩展结果时产生 Trap 异常，ExcCode 为 13；否则顺序执行。两种情况下都不写寄存器和内存。Trap 异常的受理与课下要求的异常相同。

汇编里 immediate 按有符号十进制书写，例如 `0xffff` 写作 `-1`。

### 伪代码

```verilog
imm32 = {{16{immediate[15]}}, immediate};    // 符号扩展到 32 位
if (GPR[rs] < imm32)                         // 32 位无符号比较
    SignalException(Trap);                   // ExcCode = 13
else
    PC = PC + 4;
```

### 样例

| GPR[rs] | immediate | 扩展后 | 结果 |
|---|---|---|---|
| `0x00000005` | `0x0010` | `0x00000010` | 产生 Trap，ExcCode = 13 |
| `0xfffffffe` | `0xffff` | `0xffffffff` | 产生 Trap，ExcCode = 13 |
| `0xffffffff` | `0xffff` | `0xffffffff` | 不产生异常，顺序执行 |
