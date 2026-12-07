# P7 · 12 月 2 日 · 第一套（上午）

## 通用约定

- 在你自己的 P7 CPU 上加本题功能（文件夹 `CPU`，拷自你的课下提交），原有功能全部保留。
- 规格同官方 P7：顶层 `mips` 的端口与官方 tb 一致，IM、DM 在 tb 里，同步复位；复位 PC 为 `0x3000`，异常和中断的入口为 `0x4180`；SR、Cause、EPC 是 CP0 的 12、13、14 号寄存器，受理规则同课下。
- 输出同官方 P7 tb：写寄存器 `%d@%h: $%d <= %h`，写内存 `%d@%h: *%h <= %h`（`sb`、`sh` 打印合并后的整个字）。时间不比较；写 `$0` 的输出不比较；寄存器写、内存写各自按先后顺序比较。
- 测试程序用官方 P7 指令（`add, sub, and, or, slt, sltu, lui, addi, andi, ori, lb, lh, lw, sb, sh, sw, mult, multu, div, divu, mfhi, mflo, mthi, mtlo, beq, bne, jal, jr, mfc0, mtc0, eret, syscall, nop`）和本题新增的内容。`0x4180` 处有异常处理程序：它把 Cause、EPC 等读出来写进寄存器（不写 DM），处理完再返回。
  - 课下要求的各种异常都会出现。外部中断同官方 tb：宏观 PC 第一次等于某个地址时拉高 `interrupt`，处理程序写 `0x7f20` 后撤下。测试不用 Timer 中断。
- 伪代码里 PC 指本条指令的地址，右侧的值都取本条指令执行前的旧值；没写到的寄存器、内存不改。
- 只显示 PASS / FAIL / TLE / ERROR。不卡周期：TLE 只表示在很宽的周期上限内没跑完（多半是卡死或死循环）。
- 上传 `CPU` 文件夹里的全部 `.v`。

## T1 · undo · 撤销最近一次 store

### 新增 CP0 寄存器

| 编号 | 名字 | 含义 | 复位值 | 读写 |
|---|---|---|---|---|
| 18 | UndoLo | 可撤销区的下界（32 位无符号） | 0 | `mfc0`、`mtc0` 读写全部 32 位 |
| 19 | UndoHi | 可撤销区的上界（32 位无符号） | 0 | 同上 |
| 20 | LastAddr | 最近一次被记录的 store 的字节地址 | 0 | 只能 `mfc0` 读；`mtc0` 写它无效 |
| 21 | LastOld | 那次 store 写之前、所在字的整字旧值 | 0 | 同上 |

可撤销区是 [UndoLo, UndoHi)，左闭右开；UndoLo 不小于 UndoHi 时为空。另有一个软件看不见的标志 HasRec（复位为 0），表示现在有没有可撤销的记录。

### 记录：sb、sh、sw

store 真正执行（本条没报异常、也没被中断取消），并且写的是 DM（地址 `0x0000`～`0x2fff`）时，记下这次写：LastAddr ← 地址（含低两位），LastOld ← 写之前这个地址所在字的整字，HasRec ← 1。写外设的 store 不记录。

### 新指令 undo

```asm
undo rt
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:0 |
|---|---|---|---|---|
| 内容 | 011111 | 00000 | rt | 0000000000000000 |

撤销最近一次被记录的 store：把 LastAddr 所在的字整字写回 LastOld，同时把写回之前这个字的值写进 GPR[rt]；之后这条记录作废（HasRec ← 0）。没有记录，或 LastAddr 不在可撤销区里，报 AdES（ExcCode 5），不写内存、不写 GPR、记录不变。

### 伪代码

```verilog
// sb / sh / sw：只在课下原有检查都通过（ExcCode == 0）时执行
if (is_store && 本条真正执行 && address < 32'h3000) begin
    CP0[20] <= address;
    CP0[21] <= DM[address[31:2]];             // 写之前的整字
    HasRec  <= 1'b1;
end

// undo
if (is_undo && ExcCode == 5'd0
    && (!HasRec || CP0[20] < CP0[18] || CP0[20] >= CP0[19]))
    ExcCode = 5'd5;                            // AdES
if (is_undo && 本条真正执行 && ExcCode == 5'd0) begin
    GPR[rt]           <= DM[CP0[20][31:2]];    // 写回之前的值
    DM[CP0[20][31:2]] <= CP0[21];              // 整字写回
    HasRec            <= 1'b0;
end
```

### 样例

可撤销区都是 [0x100, 0x200)。

| 之前 | 指令 | 结果 |
|---|---|---|
| 复位后 | `undo $t1` | 没有记录，报 AdES |
| DM[0x100] = `0x11223344` | `sw $t0, 0x100($0)`，$t0 = `0xaabbccdd` | 照常写；LastAddr = 0x100，LastOld = 0x11223344 |
| 接上一行 | `undo $t1` | DM[0x100] ← 0x11223344，$t1 ← 0xaabbccdd |
| 接上一行 | `undo $t1` | 记录已作废，报 AdES |
| DM[0x104] = `0x55667788` | `sb $t0, 0x107($0)`，$t0 = `0x000000ee` | DM[0x104] 变成 0xee667788；LastAddr = 0x107，LastOld = 0x55667788 |
| 接上一行 | `undo $t1` | DM[0x104] ← 0x55667788，$t1 ← 0xee667788 |
| 记录的 LastAddr = 0x200 | `undo $t1` | 0x200 不在 [0x100, 0x200) 里，报 AdES |
| 任意 | `mtc0 $t0, $20` | 无效，LastAddr 不变 |
