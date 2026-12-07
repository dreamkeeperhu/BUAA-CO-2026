# P7 · 12 月 2 日 · 第二套（上午）

## 通用约定

- 在你自己的 P7 CPU 上加本题功能（文件夹 `CPU`，拷自你的课下提交），原有功能全部保留。
- 规格同官方 P7：顶层 `mips` 的端口与官方 tb 一致，IM、DM 在 tb 里，同步复位；复位 PC 为 `0x3000`，异常和中断的入口为 `0x4180`；SR、Cause、EPC 是 CP0 的 12、13、14 号寄存器，受理规则同课下。
- 输出同官方 P7 tb：写寄存器 `%d@%h: $%d <= %h`，写内存 `%d@%h: *%h <= %h`（`sb`、`sh` 打印合并后的整个字）。时间不比较；写 `$0` 的输出不比较；寄存器写、内存写各自按先后顺序比较。
- 测试程序用官方 P7 指令（`add, sub, and, or, slt, sltu, lui, addi, andi, ori, lb, lh, lw, sb, sh, sw, mult, multu, div, divu, mfhi, mflo, mthi, mtlo, beq, bne, jal, jr, mfc0, mtc0, eret, syscall, nop`）和本题新增的内容。`0x4180` 处有异常处理程序：它把 Cause、EPC 等读出来写进寄存器（不写 DM），处理完再返回。
  - 课下要求的各种异常都会出现。外部中断同官方 tb：宏观 PC 第一次等于某个地址时拉高 `interrupt`，处理程序写 `0x7f20` 后撤下。测试不用 Timer 中断。
- 伪代码里 PC 指本条指令的地址，右侧的值都取本条指令执行前的旧值；没写到的寄存器、内存不改。
- 只显示 PASS / FAIL / TLE / ERROR。不卡周期：TLE 只表示在很宽的周期上限内没跑完（多半是卡死或死循环）。
- 上传 `CPU` 文件夹里的全部 `.v`。

## T1 · ll / sc · 链接读与条件写

### 新增状态

| 编号 | 名字 | 含义 | 复位值 | 读写 |
|---|---|---|---|---|
| 18 | LLAddr | 最近一次 `ll` 的地址 | 0 | `mfc0`、`mtc0` 读写全部 32 位；`mtc0` 写它时 LLbit 同时清 0 |
| 19 | SCFail | `sc` 失败的次数（32 位，满了回绕） | 0 | 只能 `mfc0` 读；`mtc0` 写它无效 |
| — | LLbit | 1 位，软件看不见 | 0 | — |

### 新指令

```asm
ll rt, offset(base)
sc rt, offset(base)
```

| 指令 | 31:26 | 25:21 | 20:16 | 15:0 |
|---|---|---|---|---|
| `ll` | 110000 | base | rt | offset |
| `sc` | 111000 | base | rt | offset |

地址 addr = GPR[base] + sign_ext(offset)。

- **ll**：先照 `lw` 做课下的地址检查；通过后地址不在 DM（`0x0000`～`0x2fff`）也报 AdEL（ExcCode 4）。正常时 GPR[rt] ← DM[addr]，LLAddr ← addr，LLbit ← 1。
- **sc**：先照 `sw` 做课下的地址检查；通过后地址不在 DM 也报 AdES（ExcCode 5）。不管 LLbit 是多少都要检查。正常时：
  - LLbit 为 1 且 addr 等于 LLAddr：DM[addr] ← GPR[rt]，GPR[rt] ← 1；
  - 否则不写内存，GPR[rt] ← 0，SCFail 加 1；
  - 两种情况最后都 LLbit ← 0。
- 下面这些指令真正执行时，LLbit 也清 0：`eret`；写 18 号的 `mtc0`；写到 LLAddr 所在那个字（地址 [31:2] 相同）的 `sb`、`sh`、`sw`。

被异常或中断取消的指令不产生上面任何效果。

### 伪代码

```verilog
addr  = GPR[base] + {{16{offset[15]}}, offset};
in_dm = addr < 32'h3000;

// ll（课下 lw 的检查先做）
if (is_ll && ExcCode == 5'd0 && !in_dm) ExcCode = 5'd4;
if (is_ll && 本条真正执行 && ExcCode == 5'd0) begin
    GPR[rt] <= DM[addr[31:2]];
    CP0[18] <= addr;
    LLbit   <= 1'b1;
end

// sc（课下 sw 的检查先做）
if (is_sc && ExcCode == 5'd0 && !in_dm) ExcCode = 5'd5;
if (is_sc && 本条真正执行 && ExcCode == 5'd0) begin
    if (LLbit && addr == CP0[18]) begin
        DM[addr[31:2]] <= GPR[rt];
        GPR[rt]        <= 32'd1;
    end else begin
        GPR[rt]        <= 32'd0;
        CP0[19]        <= CP0[19] + 32'd1;
    end
    LLbit <= 1'b0;
end

// 其他清 LLbit 的指令（真正执行时）
if (is_eret)                                    LLbit <= 1'b0;
if (is_mtc0 && rd == 5'd18)                     LLbit <= 1'b0;   // CP0[18] 照常写入
if (is_store && address[31:2] == CP0[18][31:2]) LLbit <= 1'b0;   // sb、sh、sw
```

### 样例

| 之前 | 指令 | 结果 |
|---|---|---|
| 复位后 | `ll $t0, 0x100($0)` | $t0 ← DM[0x100]，LLAddr = 0x100，LLbit = 1 |
| 接上一行 | `sc $t1, 0x100($0)`，$t1 = `0x1234` | DM[0x100] ← 0x1234，$t1 ← 1 |
| 接上一行 | `sc $t1, 0x100($0)` | LLbit 已是 0：不写内存，$t1 ← 0，SCFail = 1 |
| `ll` 过 0x100 | `sb $t2, 0x104($0)`，再 `sc $t1, 0x100($0)` | 0x104 不在 0x100 那个字里，sc 成功 |
| `ll` 过 0x100 | `sc $t1, 0x104($0)` | 地址不等，失败 |
| 任意 | `ll $t0, 0x7f00($0)` | 不在 DM，报 AdEL |
| 任意 | `sc $t1, 0x102($0)` | 未对齐，报 AdES |
