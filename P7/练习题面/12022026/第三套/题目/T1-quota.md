# P7 · 12 月 2 日 · 第三套（上午）

## 通用约定

- 在你自己的 P7 CPU 上加本题功能（文件夹 `CPU`，拷自你的课下提交），原有功能全部保留。
- 规格同官方 P7：顶层 `mips` 的端口与官方 tb 一致，IM、DM 在 tb 里，同步复位；复位 PC 为 `0x3000`，异常和中断的入口为 `0x4180`；SR、Cause、EPC 是 CP0 的 12、13、14 号寄存器，受理规则同课下。
- 输出同官方 P7 tb：写寄存器 `%d@%h: $%d <= %h`，写内存 `%d@%h: *%h <= %h`（`sb`、`sh` 打印合并后的整个字）。时间不比较；写 `$0` 的输出不比较；寄存器写、内存写各自按先后顺序比较。
- 测试程序用官方 P7 指令（`add, sub, and, or, slt, sltu, lui, addi, andi, ori, lb, lh, lw, sb, sh, sw, mult, multu, div, divu, mfhi, mflo, mthi, mtlo, beq, bne, jal, jr, mfc0, mtc0, eret, syscall, nop`）和本题新增的内容。`0x4180` 处有异常处理程序：它把 Cause、EPC 等读出来写进寄存器（不写 DM），处理完再返回。
  - 课下要求的各种异常都会出现。外部中断同官方 tb：宏观 PC 第一次等于某个地址时拉高 `interrupt`，处理程序写 `0x7f20` 后撤下。测试不用 Timer 中断。
- 伪代码里 PC 指本条指令的地址，右侧的值都取本条指令执行前的旧值；没写到的寄存器、内存不改。
- 只显示 PASS / FAIL / TLE / ERROR。不卡周期：TLE 只表示在很宽的周期上限内没跑完（多半是卡死或死循环）。
- 上传 `CPU` 文件夹里的全部 `.v`。

## T1 · quota · 写入配额

### 新增 CP0 寄存器

| 编号 | 名字 | 含义 | 复位值 | 读写 |
|---|---|---|---|---|
| 18 | Quota | 允许写进 DM 的字节数；0 表示不限 | 0 | `mfc0`、`mtc0` 读写全部 32 位 |
| 19 | Used | 已经用掉的字节数 | 0 | 只能 `mfc0` 读；`mtc0` 写它无效 |

写 18 号的 `mtc0` 真正执行时，Used 同时清 0（写进去的值和原来一样也清）。

### 计费：sb、sh、sw

Quota 不为 0 时，写 DM（地址 `0x0000`～`0x2fff`）的 store 要计费，`sb`、`sh`、`sw` 分别用 1、2、4 个字节：

- Used 加上这次的字节数超过 Quota：报 StoreLimit（ExcCode 23），不写内存，Used 不变；
- 否则照常写，真正执行时 Used 加上这次的字节数（加完正好等于 Quota 也能写）。

Quota 为 0 时不计费、不检查；写外设的 store 不计费、不检查。本题的检查排在课下原有的地址检查之后：课下已经要报异常的访问，照课下报。

### 新指令 bqge

```asm
bqge rs, offset
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:0 |
|---|---|---|---|---|
| 内容 | 011110 | rs | 00000 | offset |

剩余额度 Quota − Used 不小于 GPR[rs]（都按 32 位无符号）时跳转，跳转目标的算法同 `beq`，有延迟槽。

### 伪代码

```verilog
// sb / sh / sw：只在课下原有检查都通过（ExcCode == 0）时执行
bytes = is_word ? 4 : is_half ? 2 : 1;
if (is_store && ExcCode == 5'd0 && CP0[18] != 32'd0 && address < 32'h3000) begin
    if (CP0[19] + bytes > CP0[18])
        ExcCode = 5'd23;                       // StoreLimit，不写内存
    else if (本条真正执行)
        CP0[19] <= CP0[19] + bytes;
end

// mtc0
if (is_mtc0 && 本条真正执行 && rd == 5'd18) begin
    CP0[18] <= GPR[rt];
    CP0[19] <= 32'd0;
end

// bqge
if (is_bqge && CP0[18] - CP0[19] >= GPR[rs])
    PC <= PC + 4 + {{14{offset[15]}}, offset, 2'b00};
```

### 样例

| Quota | Used | 指令 | 结果 |
|---|---|---|---|
| 5 | 0 | `sb`，再 `sw`（都写 DM） | Used 先变 1，再变 5 |
| 5 | 5 | `sh` 写 DM | 5 + 2 > 5，报 23，不写 |
| 5 | 3 | `sh` 写 DM | 3 + 2 = 5，照常写，Used = 5 |
| 0 | 0 | 写 DM 的 store | 不计费，Used 一直是 0 |
| 5 | 3 | `mtc0` 把 Quota 写成 5 | Used 清 0 |
| 5 | 3 | `sw` 写 `0x7f20` | 写外设，不计费 |
| 8 | 3 | `bqge $t0, L`，$t0 = 5 | 剩 5，5 ≥ 5，跳 |
| 8 | 3 | `bqge $t0, L`，$t0 = 6 | 不跳 |
