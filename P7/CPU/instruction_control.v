// co_instruction_control：纯组合控制器，n367e1b26/nb8233b3d → "这条指令想做什么 "（无级后缀 = 静态意图）。
// 分布式译码：D/E/M/W 各级都例化一份，只接自己用得到的输出。
//
// 考场加一条指令：
//   1. instruction_encodings.v 加 n367e1b26 / nb8233b3d 宏
//   2. 这里加 wire is_xxx
//   3. 逐列填（没填的列 = 默认：不写寄存器、不写内存、顺序执行、不读寄存器…）
//   4. 把 is_xxx 加进最后的 n0b2a5953，否则会被当成 RI
//   5. 行为特殊的（条件写、条件跳、看数据才知道写谁…）：最后给它一个 n335aaba7 编号，
//      再到 mips.v 末尾"考场加指令区"按 itype_x 改对应的钩子
`include "instruction_encodings.v"
module co_instruction_control (
    input  wire [31:0] co_instruction_word,
    // 写寄存器
    output wire       nf34887fe,
    output wire [3:0] na1dc4889,
    output wire [3:0] n4a4664ff,
    // E 级
    output wire [3:0] n1dc6688a,
    output wire [3:0] nfe46dc5e,
    output wire [3:0] n705d2599,
    output wire [3:0] n47377a1c,
    output wire [3:0] n4c8b47b0,
    // M 级
    output wire       ne4d3bcce,
    output wire [3:0] nc6078ac6,
    // D 级
    output wire [3:0] n362d2a9a,
    output wire [3:0] nbe193240,
    // 冒险
    output wire [1:0] n56156055,
    output wire [1:0] n4041effa,
    output wire [1:0] n77a3b941,
    output wire       n6e2a25b5,
    // 特殊指令编号
    output wire [3:0] n335aaba7,
    // CP0 与异常
    output wire       n15c5e2c7,    // mtc0：M 级写 CP0
    output wire       na23a4d0c,    // mfc0：M 级读数换成 CP0 的
    output wire       nc8e83c2d,      // nc8e83c2d：D 级跳 EPC，没有延迟槽
    output wire       n8e93ed7c,
    output wire       n0b2a5953,     // 认得这条指令（不认得 = RI）
    output wire       n469307a5,    // 要查溢出（add / sub / addi）
    output wire       na7cd0917,      // 读内存，查 AdEL
    output wire       n7fae989b      // 写内存，查 AdES
);
    // ---------------- 指令识别 ----------------
    // 输入整条指令：n367e1b26/nb8233b3d 之外，REGIMM 类（bltz/bgez…）看 nf9360140，COP0 类看 nf753be3e
    wire [5:0] n367e1b26 = co_instruction_word[31:26];
    wire [4:0] nf753be3e     = co_instruction_word[25:21];
    wire [4:0] nf9360140     = co_instruction_word[20:16];
    wire [5:0] nb8233b3d  = co_instruction_word[5:0];

    wire na5947da1 = (n367e1b26 == `na9cf55f3);

    wire n0a6f107e  = na5947da1 & ((nb8233b3d == `n49e75946) | (nb8233b3d == `nc14583a6));   // add 当 addu
    wire nb9589299  = na5947da1 & ((nb8233b3d == `nec4e2701) | (nb8233b3d == `n4cd6ded5));   // sub 当 subu
    wire nbe95e9d4   = na5947da1 & (nb8233b3d == `n9a00a291);
    wire nd0386a0a    = na5947da1 & (nb8233b3d == `n2ae43586);
    wire n2a6c2747   = na5947da1 & (nb8233b3d == `n8fd7be7d);
    wire n208a95d9  = na5947da1 & (nb8233b3d == `n4e7627b7);
    wire nb91e86a3    = na5947da1 & (nb8233b3d == `n0a363a8e);
    wire nafc974a3  = na5947da1 & (nb8233b3d == `n090ff9b7);
    wire nc9d53fe4 = na5947da1 & (nb8233b3d == `nce3b3f30);
    wire n6fc8aef5   = na5947da1 & (nb8233b3d == `n41494af8);
    wire na2ce3aa8  = na5947da1 & (nb8233b3d == `nb7c2e5cd);
    wire nd740f801  = na5947da1 & (nb8233b3d == `n49274138);
    wire nd17fa751  = na5947da1 & (nb8233b3d == `nd0ddf61b);
    wire n2902aa5f  = na5947da1 & (nb8233b3d == `n340db49b);
    wire nec80b294  = na5947da1 & (nb8233b3d == `ne4d4d586);
    wire n5cd11a96   = na5947da1 & (nb8233b3d == `nc14583a6);    // 只给 n469307a5 用
    wire n8fbe93d4   = na5947da1 & (nb8233b3d == `n4cd6ded5);
    wire ncc6ccf9d = na5947da1 & (nb8233b3d == `nc6fe21bf);

    wire neeaad9b4 = (n367e1b26 == `n2be0ee51);
    wire n711a09c2 = (n367e1b26 == `n872ffa8e);
    wire n367b1406  = (n367e1b26 == `ncacb5425);
    wire n298c00e7  = (n367e1b26 == `n3f7ebcf5);
    wire n89e9ff1c   = (n367e1b26 == `ndeb89b40);
    wire n69bce3ef   = (n367e1b26 == `n499c7363);
    wire n0b2b0d8e   = (n367e1b26 == `n01ac33c5);
    wire n6f07a001   = (n367e1b26 == `n027fc265);
    wire n88e50dd4   = (n367e1b26 == `nb2572c02);
    wire ne125cb72   = (n367e1b26 == `nc7b14ded);
    wire naca9a845  = (n367e1b26 == `ne8931047);
    wire nc811b8f0  = (n367e1b26 == `n55a90d89);
    wire nd08a17e5  = (n367e1b26 == `n266a2651);
    wire n5355b5db = (n367e1b26 == `n292662d3) & (nf753be3e == `n210a32e8);
    wire n8ae03ee4 = (n367e1b26 == `n292662d3) & (nf753be3e == `n7c0400a8);
    wire n118228ab = (n367e1b26 == `n292662d3) & (nf753be3e == `n1143266d) & (nb8233b3d == `n18f0c57a);
    // ---- 考场新指令 ----

    // 分组：下面各列尽量用组名，新指令先看能不能并进某一组
    wire n5557c787 = n0a6f107e | nb9589299 | nbe95e9d4 | nd0386a0a | n2a6c2747 | n208a95d9;   // n1f61390d ← nf753be3e n9f5e0262 nf9360140
    wire n67860af6 = neeaad9b4 | n711a09c2 | n367b1406 | n298c00e7;                     // nf9360140 ← nf753be3e n9f5e0262 imm
    wire n429954f5     = nafc974a3 | nc9d53fe4 | n6fc8aef5 | na2ce3aa8;                   // 启动乘除
    wire na513817f     = n2902aa5f | nec80b294;
    wire ncd0b3df1     = nd740f801 | nd17fa751;
    wire nf5c5113e = naca9a845 | nc811b8f0;
    assign na7cd0917  = n89e9ff1c | n69bce3ef | n0b2b0d8e;
    assign n7fae989b = n6f07a001 | n88e50dd4 | ne125cb72;

    // ---------------- 写寄存器 ----------------
    // "满足条件才写"这里照样填 1，条件在加指令区的 grf_we_x 里加。
    assign nf34887fe        = n5557c787 | n67860af6 | na7cd0917 | ncd0b3df1 | nd08a17e5 | n5355b5db;
    assign na1dc4889  = (n5557c787 | ncd0b3df1) ? `n4f855703
                         : (nd08a17e5)      ? `n4105d93c
                         :                 `n489982bb;
    assign n4a4664ff = (na7cd0917 | n5355b5db) ? `n12ae953a
                         : (nd08a17e5) ? `ne8d8b505
                         :            `n1f2046bc;

    // ---------------- E 级：ALU / MDU ----------------
    // 新运算：instruction_encodings.v 加 ALU_XXX，integer_alu.v 加 case，这里映射。
    assign n1dc6688a = (n67860af6 | na7cd0917 | n7fae989b) ? `nb437ee01 : `nca1b6f18;
    assign n705d2599    = (neeaad9b4 | na7cd0917 | n7fae989b) ? `nbcdb31fb : `nd3903fb4;
    assign nfe46dc5e    = (nb9589299)          ? `n017797cb
                     : (nbe95e9d4 | n711a09c2) ? `nf6aab96b
                     : (nd0386a0a | n367b1406)   ? `n08b2e104
                     : (n298c00e7)           ? `n3471b6c0
                     : (n2a6c2747)           ? `n1f1ecd18
                     : (n208a95d9)          ? `nede42e00
                     :                      `n562119fc;      // addu、addi、访存算地址
    assign n47377a1c    = (nafc974a3)  ? `na308038d
                     : (nc9d53fe4) ? `nff69f762
                     : (n6fc8aef5)   ? `nc6334955
                     : (na2ce3aa8)  ? `n2471ec41
                     : (n2902aa5f)  ? `n93604f0a
                     : (nec80b294)  ? `n35a5c6cb
                     :              `ndf3c7fd2;
    assign n4c8b47b0 = (nd740f801) ? `n4dbada3b
                     : (nd17fa751) ? `naf9a2fb1
                     :             `nb2fc1607;

    // ---------------- M 级：访存 ----------------
    // "满足条件才写内存"这里照样填 1，条件在加指令区的 naaff3b19 里加。
    assign ne4d3bcce = n7fae989b;
    assign nc6078ac6 = (n0b2b0d8e | ne125cb72) ? `n939b05a9
                 : (n69bce3ef | n88e50dd4) ? `n1b3f7919
                 :                   `nbd4c3a8d;

    // ---------------- D 级：下一条 PC ----------------
    // 新 nbab5f49f 类也选 nef25a107；比较方式加 CMP_XXX，或在加指令区直接改 ne1687bfe。
    assign n362d2a9a = (nf5c5113e) ? `nef25a107
                  : (nb91e86a3)  ? `ne9c2fc4d
                  : (nd08a17e5) ? `nc8192842
                  :            `n17cf8a11;
    assign nbe193240 = (nc811b8f0) ? `n996381c8 : `ndb5d81d6;

    // ---------------- 冒险 ----------------
    // Tuse 取 "最早用到的那一级 "；字段存在不代表会读。
    assign n56156055 = (nf5c5113e | nb91e86a3)                           ? `n5a8e8ec5
                   : (n5557c787 | n67860af6 | na7cd0917 | n7fae989b | n429954f5 | na513817f) ? `nfa63325c
                   :                                              `na72c843d;
    assign n4041effa = (nf5c5113e)                                   ? `n5a8e8ec5
                   : (n5557c787 | n429954f5)                              ? `nfa63325c
                   : (n7fae989b | n8ae03ee4)                          ? `n73364dc8
                   :                                              `na72c843d;
    // Tnew：在 E 级时还要几拍出结果。
    assign n77a3b941    = (na7cd0917 | n5355b5db)                           ? 2'b10
                   : (n5557c787 | n67860af6 | ncd0b3df1 | nd08a17e5)            ? 2'b1
                   :                                              2'b0;
    // 读写 n64f6d33a/n7891badf 的指令：MDU 忙时在 D 级等
    assign n6e2a25b5 = n429954f5 | na513817f | ncd0b3df1;

    // ---------------- 特殊指令编号 ----------------
    // 平时为 0。行为特殊的新指令编 1、2、3…，加指令区用 nf306af00/e/m/w 判断。
    // 例：assign n335aaba7 = is_bxxal ? 4'd1 : is_lwxx ? 4'd2 : 4'd0;
    assign n335aaba7 = 4'b0;

    // ---------------- CP0 与异常 ----------------
    // mfc0 照 lw：M 级读、Tnew 2、走 n12ae953a；mtc0 照 sw：M 级用 nf9360140（n73364dc8）。
    assign n15c5e2c7  = n8ae03ee4;
    assign na23a4d0c  = n5355b5db;
    assign nc8e83c2d    = n118228ab;
    assign n8e93ed7c = ncc6ccf9d;
    assign n469307a5  = n5cd11a96 | n8fbe93d4 | neeaad9b4;
    // 上面认得的指令都要在这里，考场新指令也要加进来
    assign n0b2a5953   = n5557c787 | n67860af6 | na7cd0917 | n7fae989b | n429954f5 | na513817f | ncd0b3df1 | nf5c5113e
                   | nb91e86a3 | nd08a17e5 | ncc6ccf9d | n5355b5db | n8ae03ee4 | n118228ab;
endmodule
