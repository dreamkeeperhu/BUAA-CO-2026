# P7 · 12 月 2 日 · 第四套（下午）

## 通用约定

- 在你自己的 P7 CPU 上加本题功能（文件夹 `CPU`，拷自你的课下提交），原有功能全部保留。
- 规格同官方 P7：顶层 `mips` 的端口与官方 tb 一致，IM、DM 在 tb 里，同步复位；复位 PC 为 `0x3000`，异常和中断的入口为 `0x4180`；SR、Cause、EPC 是 CP0 的 12、13、14 号寄存器，受理规则同课下。
- 输出同官方 P7 tb：写寄存器 `%d@%h: $%d <= %h`，写内存 `%d@%h: *%h <= %h`（`sb`、`sh` 打印合并后的整个字）。时间不比较；写 `$0` 的输出不比较；寄存器写、内存写各自按先后顺序比较。
- 测试程序用官方 P7 指令（`add, sub, and, or, slt, sltu, lui, addi, andi, ori, lb, lh, lw, sb, sh, sw, mult, multu, div, divu, mfhi, mflo, mthi, mtlo, beq, bne, jal, jr, mfc0, mtc0, eret, syscall, nop`）和本题新增的内容。`0x4180` 处有异常处理程序：它把 Cause、EPC 等读出来写进寄存器（不写 DM），处理完再返回。
  - 课下要求的各种异常都会出现。外部中断同官方 tb：宏观 PC 第一次等于某个地址时拉高 `interrupt`，处理程序写 `0x7f20` 后撤下。测试不用 Timer 中断。
- 伪代码里 PC 指本条指令的地址，右侧的值都取本条指令执行前的旧值；没写到的寄存器、内存不改。
- 只显示 PASS / FAIL / TLE / ERROR。不卡周期：TLE 只表示在很宽的周期上限内没跑完（多半是卡死或死循环）。
- 上传 `CPU` 文件夹里的全部 `.v`。

## T1 · casx · 带掩码的比较交换

### 新增 CP0 寄存器

| 编号 | 名字 | 含义 | 复位值 | 读写 |
|---|---|---|---|---|
| 18 | CasCmp | 比较值 | 0 | `mfc0`、`mtc0` 读写全部 32 位 |
| 19 | CasMask | 参与比较、交换的位 | 0 | 同上 |
| 20 | CasFail | 比较不相等的次数（32 位，满了回绕） | 0 | 只能 `mfc0` 读；`mtc0` 写它无效 |

### 新指令 casx

```asm
casx rt, offset(base)
```

| 位段 | 31:26 | 25:21 | 20:16 | 15:0 |
|---|---|---|---|---|
| 内容 | 111010 | base | rt | offset |

地址 addr = GPR[base] + sign_ext(offset)，按 32 位算，溢出不管。casx 访问 addr 所在的那个字：不检查对齐，也不做课下 load / store 的那些地址检查；只有 addr 不在 DM（`0x0000`～`0x2fff`）时报 AdES（ExcCode 5）。

正常时读出那个字的旧值 old：

- old 和 CasCmp 在 CasMask 为 1 的那些位上都相同：把那个字里 CasMask 为 1 的位换成 GPR[rt] 对应的位，其他位不变；
- 否则不写内存，CasFail 加 1。

两种情况 GPR[rt] 都 ← old。

### 伪代码

```verilog
addr = GPR[base] + {{16{offset[15]}}, offset};
if (is_casx && ExcCode == 5'd0 && addr >= 32'h3000)
    ExcCode = 5'd5;                                          // AdES
if (is_casx && 本条真正执行 && ExcCode == 5'd0) begin
    old = DM[addr[31:2]];
    if ((old & CP0[19]) == (CP0[18] & CP0[19]))
        DM[addr[31:2]] <= (old & ~CP0[19]) | (GPR[rt] & CP0[19]);
    else
        CP0[20] <= CP0[20] + 32'd1;
    GPR[rt] <= old;
end
```

### 样例

| CasCmp | CasMask | 之前 | 指令 | 结果 |
|---|---|---|---|---|
| `0x12340000` | `0xffff0000` | DM[0x100] = `0x1234abcd`，$t1 = `0x5678ffff` | `casx $t1, 0x100($0)` | 相同：DM[0x100] ← `0x5678abcd`，$t1 ← `0x1234abcd` |
| `0x12340000` | `0xffff0000` | DM[0x100] = `0x1235abcd` | `casx $t1, 0x100($0)` | 不同：不写内存，$t1 ← `0x1235abcd`，CasFail 加 1 |
| `0` | `0` | DM[0x104] = `0x11112222`，$t1 = `0x9` | `casx $t1, 0x104($0)` | 掩码为 0 一定相同：DM[0x104] ← `0x11112222`（原值），$t1 ← `0x11112222` |
| 任意 | 任意 | — | `casx $t1, 0x3000($0)` | 不在 DM，报 AdES |
