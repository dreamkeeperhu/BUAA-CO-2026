`ifndef n6a596c97
`define n6a596c97

// ============================================================
// 存储器与地址
// ============================================================
`define n932d3638 32'b11000000000000   // 复位后的 PC
`define n77c6ddc3 4096          // IM 4096 字 = 16KiB
`define nc14b23b0 3072          // DM 3072 字 = 12KiB

// ============================================================
// 指令编码。考场加指令：题面给的 n68f6202f / nc871eca9 在对应段末尾加一行。
// ============================================================
`define nd765bd3a 6'h0
`define n255d7f30   6'h3
`define nbba499e9   6'h4
`define nc3567ef2   6'h5
`define nb9444aaa  6'h8
`define na3952c4a  6'hc
`define n575ffcf9   6'hd
`define ndc2cefc5   6'hf
`define nf968a0c4    6'h20
`define n4715d253    6'h21
`define n71eea4bb    6'h23
`define n959e9f9f    6'h28
`define n10f3f59a    6'h29
`define n4243db99    6'h2b
// ---- 考场新 n68f6202f ----

// add/sub 不查溢出，和 addu/subu 做同样的事。
`define n1a34e6fe    6'h8
`define n2b3b7738  6'h10
`define ned6162fb  6'h11
`define n361a5e59  6'h12
`define n344253ce  6'h13
`define n25612776  6'h18
`define n7d96ea05 6'h19
`define n31928f88   6'h1a
`define nd1593ef9  6'h1b
`define n4a89e2ec   6'h20
`define n52e6806b  6'h21
`define n68fadcd5   6'h22
`define n02cc0437  6'h23
`define nccaa2d61   6'h24
`define ne5fa3f2b    6'h25
`define n682c53eb   6'h2a
`define n50935f96  6'h2b
// ---- 考场新 nc871eca9 ----

// ============================================================
// co_instruction_control 输出的选择信号（统一 4 位，留足编号）
// 宏名 = 信号名去掉 _sel/_op 的大写 + 选项。新选项接着往下编号。
// ============================================================
// GRF 写哪个寄存器（writeback_stage.v）
`define n10e33a2a 4'b0
`define n1f4f51f9 4'b1
`define n1f70711c 4'b10   // 固定 $31（jal、各种 xxxal）
`define nd4be3c0f 4'b11   // 写回 base / ne2481234

// GRF 写什么（writeback_stage.v）
`define n90b37fb3 4'b0   // n755106ad（mfhi/mflo 也走这里，见 E_OUT_*）
`define n17974098  4'b1   // n6baaed05
`define n1b60fbea 4'b10   // 自己的 PC+8（有延迟槽）
`define n7182dd1b 4'b11   // 本条指令的 ne2481234 值
`define n5b01a3c9 4'b100   // 本条指令的 nea89b91e 值
`define n90181702 4'b101   // 备用值 n1b277e74（加指令区自己算好塞进去）
`define nc0cc9026 4'b110   // 自己的 PC+4（个别链接类题目要求写 PC+4）

// ALU 第二个操作数
`define n20ce9c49 4'b0
`define n28db7bce 4'b1

// 立即数扩展
`define n5276a2ac 4'b0
`define n6b9b85c3 4'b1

// ALU 运算（integer_alu.v），描述"做什么运算 "
`define na109d517  4'b0
`define nb48b64d7  4'b1
`define n00688c42  4'b10
`define n10be8f0a   4'b11
`define n929a5756  4'b100
`define nc450024c  4'b101
`define necef1109 4'b110

// E 级结果取谁（execute_stage.v）：mfhi/mflo 把 n157251cc/n5a60fd19 当成"E 级算出的数 "往下送
`define nb9f7c406 4'b0
`define n0a4685fe  4'b1
`define n47b38f8c  4'b10

// 下一条 PC（mips.v 的 co_default_next_pc）
`define nc5c7dcb0    4'b0
`define na714b29b 4'b1   // 16 位偏移的 n1bf879db 类；跳不跳看 nb1f8f466
`define ndd714b67     4'b10   // 跳到 ne2481234
`define n277fb7db    4'b11   // 26 位直接地址

// n1bf879db 类怎么比（branch_compare.v）
`define nbd172298 4'b0
`define n38111d6d 4'b1

// 访存宽度（memory_access_stage.v），读写共用
`define n1fee5c52 4'b0
`define n49e7fc25 4'b1
`define n1cbcd4ed 4'b10

// 乘除单元做什么（multiply_divide_unit.v），不碰 n157251cc/n5a60fd19 的指令走 NONE
`define nf2fe3ec1  4'b0
`define nbd8ad33f  4'b1
`define n09d03d47 4'b10
`define nf269ff6d   4'b11
`define n7dee88a0  4'b100
`define nf5cc2118  4'b101
`define n944ce8c3  4'b110

// ============================================================
// 冒险：Tuse / Tnew（都是 "从现在起还要几拍"）
// ============================================================
`define nf472e36d    2'b0   // D 级就用（n1bf879db 类比较、jr）
`define nd8ea7456    2'b1   // E 级用（ALU、算地址、乘除）
`define nb98a5507    2'b10   // M 级才用（nc12a8140 的数据、M 级才比较的操作数）
`define n8fbb7b59 2'b11   // 不读
// Tnew 是 "在 E 级时"还要几拍出结果：ALU 类 1，nfe7cc791 类 2，不写 0。
// 规则：Tnew > Tuse 就暂停。Tnew 最大 2 < n8fbb7b59， "不读"永远不会停。

`endif
