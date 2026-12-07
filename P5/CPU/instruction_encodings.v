`ifndef n4050bda0
`define n4050bda0

// ============================================================
// 存储器与地址
// ============================================================
`define n28d0d52a 32'b11000000000000   // 复位后的 PC
`define n7953794f 4096          // IM 4096 字 = 16KiB
`define na1d9f6ab 3072          // DM 3072 字 = 12KiB

// ============================================================
// 指令编码。考场加指令：题面给的 nd3eddd1c / n1baf0125 在对应段末尾加一行。
// ============================================================
`define n7947d52e 6'h0
`define n08651637   6'h3
`define n4965de66   6'h4
`define nb34d06f9   6'hd
`define nf3e85633   6'hf
`define nb8706445    6'h23
`define ne3b101d1    6'h2b
// ---- 考场新 nd3eddd1c ----

// add/sub 不查溢出，和 addu/subu 做同样的事。
`define nd58d7813    6'h8
`define n2bf4f1b3   6'h20
`define n44f3e1e0  6'h21
`define n47dae6bf   6'h22
`define n3e4bd12e  6'h23
// ---- 考场新 n1baf0125 ----

// ============================================================
// co_instruction_control 输出的选择信号（统一 4 位，留足编号）
// 宏名 = 信号名去掉 _sel/_op 的大写 + 选项。新选项接着往下编号。
// ============================================================
// GRF 写哪个寄存器（writeback_stage.v）
`define n035da5bb 4'b0
`define nff9e50dd 4'b1
`define n3689cd6a 4'b10   // 固定 $31（jal、各种 xxxal）
`define n7c9e812e 4'b11   // 写回 base / n50529732

// GRF 写什么（writeback_stage.v）
`define n696e033e 4'b0   // n407c7bb7
`define n49553e18  4'b1   // n71cff8c7
`define n37a03f75 4'b10   // 自己的 PC+8（有延迟槽）
`define n71b9cea7 4'b11   // 本条指令的 n50529732 值
`define n1c2d7588 4'b100   // 本条指令的 n170a4080 值
`define n4884b359 4'b101   // 备用值 n6271c382（加指令区自己算好塞进去）
`define ne4518a9f 4'b110   // 自己的 PC+4（个别链接类题目要求写 PC+4）

// ALU 第二个操作数
`define nffd41dd5 4'b0
`define n3c7246d9 4'b1

// 立即数扩展
`define n92326b99 4'b0
`define n433bd72d 4'b1

// ALU 运算（integer_alu.v），描述"做什么运算 "
`define n5a03c174  4'b0
`define n7b833d28  4'b1
`define nbd9cb09c   4'b11
`define n3442e0f3  4'b100


// 下一条 PC（mips.v 的 co_default_next_pc）
`define n0728165a    4'b0
`define nc4eb35bc 4'b1   // 16 位偏移的 nac635424 类；跳不跳看 n0b6ff2ba
`define n4a7a5956     4'b10   // 跳到 n50529732
`define ne10e21e7    4'b11   // 26 位直接地址

// nac635424 类怎么比（branch_compare.v）
`define n1d4dfca9 4'b0



// ============================================================
// 冒险：Tuse / Tnew（都是 "从现在起还要几拍"）
// ============================================================
`define nf3890b14    2'b0   // D 级就用（nac635424 类比较、jr）
`define nd3c2bbd4    2'b1   // E 级用（ALU、算地址）
`define na71445f8    2'b10   // M 级才用（nd93bda52 的数据、M 级才比较的操作数）
`define nbcaf8814 2'b11   // 不读
// Tnew 是 "在 E 级时"还要几拍出结果：ALU 类 1，n63f9e547 类 2，不写 0。
// 规则：Tnew > Tuse 就暂停。Tnew 最大 2 < nbcaf8814， "不读"永远不会停。

`endif
