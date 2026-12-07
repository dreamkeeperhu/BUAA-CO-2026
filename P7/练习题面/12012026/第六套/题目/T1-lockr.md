# P7 · 12 月 1 日 · 第六套（下午加练）

## 通用约定

- 在你自己的 P7 CPU 上加本题功能（文件夹 `CPU`，拷自你的课下提交），原有功能全部保留。
- 规格同官方 P7：顶层 `mips` 的端口与官方 tb 一致，IM、DM 在 tb 里，同步复位；复位 PC 为 `0x3000`，异常和中断的入口为 `0x4180`；SR、Cause、EPC 是 CP0 的 12、13、14 号寄存器，受理规则同课下。
- 输出同官方 P7 tb：写寄存器 `%d@%h: $%d <= %h`，写内存 `%d@%h: *%h <= %h`（`sb`、`sh` 打印合并后的整个字）。时间不比较；写 `$0` 的输出不比较；寄存器写、内存写各自按先后顺序比较。
- 测试程序用官方 P7 指令（`add, sub, and, or, slt, sltu, lui, addi, andi, ori, lb, lh, lw, sb, sh, sw, mult, multu, div, divu, mfhi, mflo, mthi, mtlo, beq, bne, jal, jr, mfc0, mtc0, eret, syscall, nop`）和本题新增的内容。`0x4180` 处有异常处理程序：它把 Cause、EPC 等读出来写进寄存器和内存，处理完再返回。
  - 课下要求的各种异常都会出现。外部中断同官方 tb：宏观 PC 第一次等于某个地址时拉高 `interrupt`，处理程序写 `0x7f20` 后撤下。测试不用 Timer 中断。
- 伪代码里 PC 指本条指令的地址，右侧的值都取本条指令执行前的旧值；没写到的寄存器、内存不改。
- 只显示 PASS / FAIL / TLE / ERROR。不卡周期：TLE 只表示在很宽的周期上限内没跑完（多半是卡死或死循环）。
- 上传 `CPU` 文件夹里的全部 `.v`。

## T1 · lockr · 锁定一段内存

### 新增 CP0 寄存器

| 编号 | 名字 | 含义 | 复位值 | 读写 |
|---|---|---|---|---|
| 18 | LockLo | 锁定区的下界（32 位无符号） | 0 | `mfc0`、`mtc0` 读写全部 32 位；`lockr` 也会写 |
| 19 | LockHi | 锁定区的上界（32 位无符号） | 0 | 同上 |

锁定区是 [LockLo, LockHi)，左闭右开。LockLo 不小于 LockHi 时锁定区为空，不限制任何访问。

### 新指令 lockr

```asm
lockr rs, rt
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:11 | 10:6 | 5:0 |
|---|---|---|---|---|---|---|
| 内容 | 011101 | rs | rt | 00000 | 00000 | 000000 |

把锁定区设成从 GPR[rs] 开始、长 GPR[rt] 个字节。两数之和超过 32 位时报 Ov（ExcCode 12），18、19 号都不写。`lockr` 不写 GPR、不写内存，只在真正执行（本条没报异常、也没被中断取消）时写入。

### 访存检查

- **store**（`sw`、`sh`、`sb`）：写的字节里**至少有一个**落在锁定区里（一个、几个、全部都算），就报 AdES（ExcCode 5），不写内存。
- **load**（`lw`、`lh`、`lb`）：读的字节**一部分在锁定区里、一部分在外面**，就报 AdEL（ExcCode 4），不写寄存器。全部在里面、或全部在外面，都正常读。
- 本题的检查排在课下原有的地址检查之后：课下已经要报异常的访问，照课下报。

### 伪代码

```verilog
// lockr
sum = {1'b0, GPR[rs]} + {1'b0, GPR[rt]};       // 33 位
if (is_lockr && ExcCode == 5'd0 && sum[32])
    ExcCode = 5'd12;                            // Ov，不写
if (is_lockr && 本条真正执行 && ExcCode == 5'd0) begin
    CP0[18] <= GPR[rs];
    CP0[19] <= sum[31:0];
end

// 访存：只在课下原有检查都通过（ExcCode == 0）时执行
bytes  = is_word ? 4 : is_half ? 2 : 1;
first  = {1'b0, address};                       // 第一个字节，33 位
last   = first + bytes - 33'd1;                 // 最后一个字节
lo     = {1'b0, CP0[18]};
hi     = {1'b0, CP0[19]};
touch  = (first < hi) && (last >= lo);          // 有字节在锁定区里
inside = (first >= lo) && (last < hi);          // 全部字节都在锁定区里
if (ExcCode == 5'd0 && lo < hi) begin
    if (is_store && touch)            ExcCode = 5'd5;   // AdES，不写内存
    if (is_load  && touch && !inside) ExcCode = 5'd4;   // AdEL，不写寄存器
end
```

### 样例

| 锁定区 | 指令 | 结果 |
|---|---|---|
| 复位后（空） | `lockr $t0, $t1`，$t0 = `0x100`，$t1 = `0x10` | 写入：LockLo = 0x100，LockHi = 0x110 |
| 任意 | `lockr $t0, $t1`，$t0 = `0xfffffff0`，$t1 = `0x10` | 和是 2^32，报 Ov，18、19 号不变 |
| [0x100, 0x110) | `sb` 地址 `0x10f` | 0x10f 在里面，报 AdES |
| [0x100, 0x110) | `sw` 地址 `0x110` | 0x110～0x113 全在外面，正常写 |
| [0x102, 0x10f) | `lw` 地址 `0x100` | 0x100、0x101 在外面，0x102、0x103 在里面，报 AdEL |
| [0x102, 0x10f) | `lh` 地址 `0x10e` | 0x10e 在里面，0x10f 在外面，报 AdEL |
| [0x102, 0x10f) | `lw` 地址 `0x108` | 0x108～0x10b 全在里面，正常读 |
| LockLo = LockHi = `0x200`（空） | `sw` 地址 `0x200` | 不限制，正常写 |
| 任意 | `mtc0 $t0, $18` | 照常写进 18 号 |
