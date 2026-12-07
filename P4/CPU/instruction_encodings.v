`ifndef n6165c4c9
`define n6165c4c9

// ============================================================
// 存储器与地址
// ============================================================
`define n287c8b07 32'b11000000000000   // 复位后的 PC
`define n4211f2d4 4096          // IM 4096 字 = 16KiB
`define n35e1048c 3072          // DM 3072 字 = 12KiB

// ============================================================
// 指令编码。考场加指令：题面给的 nc50ebd41 / nd8c2c452 在对应段末尾加一行。
// ============================================================
`define n6bd6fae3 6'h0
`define n3f3bb65e   6'h3
`define n5783e58b   6'h4
`define n31288d1d   6'hd
`define ne7d3ae02   6'hf
`define nbe91a3e7    6'h23
`define n4330155b    6'h2b
// ---- 考场新 nc50ebd41 ----

// add/sub 不查溢出，和 addu/subu 做同样的事。
`define nc68f082c    6'h8
`define n07cba347   6'h20
`define n99fff27e  6'h21
`define n4810bda6   6'h22
`define ne6b5854d  6'h23
// ---- 考场新 nd8c2c452 ----

// ============================================================
// co_instruction_control 输出的选择信号（统一 4 位，留足编号）
// 宏名 = 信号名去掉 _sel/_op 的大写 + 选项。新选项接着往下编号。
// ============================================================
// GRF 写哪个寄存器（writeback_stage.v）
`define n41928ccd 4'b0
`define nc46fc6cc 4'b1
`define n6145a938 4'b10   // 固定 $31（jal、各种 xxxal）
`define n2ed08c1b 4'b11   // 写回 base / nf5ff5979

// GRF 写什么（writeback_stage.v）
`define n4d551395 4'b0   // n9d182dbf
`define nc848559b  4'b1   // n2f5aa544
`define nb37ca381 4'b11   // 本条指令的 nf5ff5979 值
`define n00b29279 4'b100   // 本条指令的 na9851399 值
`define n7de5ee71 4'b10   // 自己的 PC+4（P4 没有延迟槽，jal 写 PC+4）

// ALU 第二个操作数
`define nce295145 4'b0
`define n1dc3ca36 4'b1

// 立即数扩展
`define n36de9659 4'b0
`define n970cbd70 4'b1

// ALU 运算（integer_alu.v），描述"做什么运算"
`define n9f1397aa  4'b0
`define ne1da17d8  4'b1
`define n039b7bc7   4'b11
`define n0865000a  4'b100


// 下一条 PC（mips.v 的 co_default_next_pc）
`define ne72ff925    4'b0
`define ncfab6adb 4'b1   // 16 位偏移的 n506bc96e 类；跳不跳看 n7275ee82
`define n9a0be7d9     4'b10   // 跳到 nf5ff5979
`define n50172034    4'b11   // 26 位直接地址

// n506bc96e 类怎么比（branch_compare.v）
`define nbacab6ef 4'b0



`endif
