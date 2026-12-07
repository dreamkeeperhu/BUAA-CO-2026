`ifndef n887c2dac
`define n887c2dac

// ============================================================
// 存储器与地址
// ============================================================
`define n9749e992 32'b11000000000000   // 复位后的 PC
`define n510246e1 4096          // IM 4096 字 = 16KiB
`define n3b3bcf18 3072          // DM 3072 字 = 12KiB

// ============================================================
// 指令编码。考场加指令：题面给的 n367e1b26 / nb8233b3d 在对应段末尾加一行。
// ============================================================
`define na9cf55f3 6'h0
`define n266a2651   6'h3
`define ne8931047   6'h4
`define n55a90d89   6'h5
`define n2be0ee51  6'h8
`define n872ffa8e  6'hc
`define ncacb5425   6'hd
`define n3f7ebcf5   6'hf
`define n01ac33c5    6'h20
`define n499c7363    6'h21
`define ndeb89b40    6'h23
`define nc7b14ded    6'h28
`define nb2572c02    6'h29
`define n027fc265    6'h2b
`define n292662d3  6'h10   // mfc0 / mtc0 / nc8e83c2d，靠 nf753be3e 字段区分
// ---- 考场新 n367e1b26 ----

// add/sub/addi 和 addu/subu 算法相同，另外查溢出（co_instruction_control 的 n469307a5）。
`define n0a363a8e    6'h8
`define nc6fe21bf 6'hc
`define n49274138  6'h10
`define n340db49b  6'h11
`define nd0ddf61b  6'h12
`define ne4d4d586  6'h13
`define n090ff9b7  6'h18
`define nce3b3f30 6'h19
`define n41494af8   6'h1a
`define nb7c2e5cd  6'h1b
`define nc14583a6   6'h20
`define n49e75946  6'h21
`define n4cd6ded5   6'h22
`define nec4e2701  6'h23
`define n9a00a291   6'h24
`define n2ae43586    6'h25
`define n8fd7be7d   6'h2a
`define n4e7627b7  6'h2b
// ---- 考场新 nb8233b3d ----

// COP0 类：n367e1b26 = n292662d3，按 nf753be3e 字段（co_instruction_word[25:21]）区分
`define n210a32e8    5'h0
`define n7c0400a8    5'h4
`define n1143266d    5'h10
`define n18f0c57a 6'h18   // nc8e83c2d = 0x42000018

// ============================================================
// co_instruction_control 输出的选择信号（统一 4 位，留足编号）
// 宏名 = 信号名去掉 _sel/_op 的大写 + 选项。新选项接着往下编号。
// ============================================================
// GRF 写哪个寄存器（writeback_stage.v）
`define n489982bb 4'b0
`define n4f855703 4'b1
`define n4105d93c 4'b10   // 固定 $31（jal、各种 xxxal）
`define n45ac5175 4'b11   // 写回 base / nf753be3e

// GRF 写什么（writeback_stage.v）
`define n1f2046bc 4'b0   // n87ae0e8b（mfhi/mflo 也走这里，见 E_OUT_*）
`define n12ae953a  4'b1   // n3a65072b
`define ne8d8b505 4'b10   // 自己的 PC+8（有延迟槽）
`define na2d2cfd0 4'b11   // 本条指令的 nf753be3e 值
`define n547242df 4'b100   // 本条指令的 nf9360140 值
`define n1c37a0c8 4'b101   // 备用值 nda7325f4（加指令区自己算好塞进去）
`define n4d8b2170 4'b110   // 自己的 PC+4（个别链接类题目要求写 PC+4）

// ALU 第二个操作数
`define nca1b6f18 4'b0
`define nb437ee01 4'b1

// 立即数扩展
`define nd3903fb4 4'b0
`define nbcdb31fb 4'b1

// ALU 运算（integer_alu.v），描述"做什么运算 "
`define n562119fc  4'b0
`define n017797cb  4'b1
`define nf6aab96b  4'b10
`define n08b2e104   4'b11
`define n3471b6c0  4'b100
`define n1f1ecd18  4'b101
`define nede42e00 4'b110

// E 级结果取谁（execute_stage.v）：mfhi/mflo 把 n64f6d33a/n7891badf 当成"E 级算出的数 "往下送
`define nb2fc1607 4'b0
`define n4dbada3b  4'b1
`define naf9a2fb1  4'b10

// 下一条 PC（mips.v 的 co_default_next_pc）
`define n17cf8a11    4'b0
`define nef25a107 4'b1   // 16 位偏移的 nbab5f49f 类；跳不跳看 ne1687bfe
`define ne9c2fc4d     4'b10   // 跳到 nf753be3e
`define nc8192842    4'b11   // 26 位直接地址

// nbab5f49f 类怎么比（branch_compare.v）
`define ndb5d81d6 4'b0
`define n996381c8 4'b1

// 访存宽度（memory_access_stage.v），读写共用
`define nbd4c3a8d 4'b0
`define n1b3f7919 4'b1
`define n939b05a9 4'b10

// 乘除单元做什么（multiply_divide_unit.v），不碰 n64f6d33a/n7891badf 的指令走 NONE
`define ndf3c7fd2  4'b0
`define na308038d  4'b1
`define nff69f762 4'b10
`define nc6334955   4'b11
`define n2471ec41  4'b100
`define n93604f0a  4'b101
`define n35a5c6cb  4'b110

// ============================================================
// 冒险：Tuse / Tnew（都是 "从现在起还要几拍"）
// ============================================================
`define n5a8e8ec5    2'b0   // D 级就用（nbab5f49f 类比较、jr）
`define nfa63325c    2'b1   // E 级用（ALU、算地址、乘除）
`define n73364dc8    2'b10   // M 级才用（n7fae989b 的数据、M 级才比较的操作数）
`define na72c843d 2'b11   // 不读
// Tnew 是 "在 E 级时"还要几拍出结果：ALU 类 1，na7cd0917 类 2，不写 0。
// 规则：Tnew > Tuse 就暂停。Tnew 最大 2 < na72c843d， "不读"永远不会停。

// ============================================================
// 异常
// ============================================================
`define n8f8122b3   32'b100000110000000   // 异常处理程序入口
// ExcCode（5 位，0 = 没出事；中断也是 0，由 CP0 自己区分）
`define n43388dbf    5'b0
`define nc75447ab     5'b0
`define nff80395d    5'b100    // 取指 / 取数地址错
`define n9c078ce5    5'b101    // 存数地址错
`define n8e85d468 5'b1000
`define n5f846d7a      5'b1010   // 认不出的指令
`define n0b75d226      5'b1100   // 溢出
// ---- 考场新 ExcCode ----

`endif
