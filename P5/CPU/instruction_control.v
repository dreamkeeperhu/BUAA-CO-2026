// co_instruction_control：纯组合控制器，nd3eddd1c/n1baf0125 → "这条指令想做什么 "（无级后缀 = 静态意图）。
// 分布式译码：D/E/M/W 各级都例化一份，只接自己用得到的输出。
//
// 考场加一条指令：
//   1. instruction_encodings.v 加 nd3eddd1c / n1baf0125 宏
//   2. 这里加 wire is_xxx
//   3. 逐列填（没填的列 = 默认：不写寄存器、不写内存、顺序执行、不读寄存器…）
//   4. 行为特殊的（条件写、条件跳、看数据才知道写谁…）：最后给它一个 nec6b6fd4 编号，
//      再到 mips.v 末尾"考场加指令区"按 itype_x 改对应的钩子
`include "instruction_encodings.v"
module co_instruction_control (
    input  wire [31:0] co_instruction_word,
    // 写寄存器
    output wire       nb8891b01,
    output wire [3:0] n6767de0a,
    output wire [3:0] n87416039,
    // E 级
    output wire [3:0] n7daff7ad,
    output wire [3:0] nc6198961,
    output wire [3:0] n6e8d35b2,
    // M 级
    output wire       n564c1937,
    // D 级
    output wire [3:0] n0a6b96be,
    output wire [3:0] nda0a4bbe,
    // 冒险
    output wire [1:0] n7e8dd67b,
    output wire [1:0] n6426f39c,
    output wire [1:0] n451e89df,
    // 特殊指令编号
    output wire [3:0] nec6b6fd4
);
    // ---------------- 指令识别 ----------------
    // 输入整条指令：nd3eddd1c/n1baf0125 之外，REGIMM 类（bltz/bgez…）看 n170a4080，COP0 类看 n50529732
    wire [5:0] nd3eddd1c = co_instruction_word[31:26];
    wire [4:0] n50529732     = co_instruction_word[25:21];
    wire [4:0] n170a4080     = co_instruction_word[20:16];
    wire [5:0] n1baf0125  = co_instruction_word[5:0];

    wire nfe8afd86 = (nd3eddd1c == `n7947d52e);

    wire n7db23816 = nfe8afd86 & ((n1baf0125 == `n44f3e1e0) | (n1baf0125 == `n2bf4f1b3));   // add 当 addu
    wire n9d0a007b = nfe8afd86 & ((n1baf0125 == `n3e4bd12e) | (n1baf0125 == `n47dae6bf));   // sub 当 subu
    wire n4f938924   = nfe8afd86 & (n1baf0125 == `nd58d7813);

    wire n5ee402d4 = (nd3eddd1c == `nb34d06f9);
    wire n880a777b = (nd3eddd1c == `nf3e85633);
    wire n13b9a072  = (nd3eddd1c == `nb8706445);
    wire n1da928eb  = (nd3eddd1c == `ne3b101d1);
    wire ncb49d374 = (nd3eddd1c == `n4965de66);
    wire n44413675 = (nd3eddd1c == `n08651637);
    // ---- 考场新指令 ----

    // 分组：下面各列尽量用组名，新指令先看能不能并进某一组
    wire n248c353f = n7db23816 | n9d0a007b;   // n70d14ccb ← n50529732 naf955e53 n170a4080
    wire na89ae184 = n5ee402d4 | n880a777b;     // n170a4080 ← n50529732 naf955e53 imm
    wire n63f9e547   = n13b9a072;
    wire nd93bda52  = n1da928eb;
    wire n0f2285d1 = ncb49d374;

    // ---------------- 写寄存器 ----------------
    // "满足条件才写"这里照样填 1，条件在加指令区的 grf_we_x 里加。
    assign nb8891b01        = n248c353f | na89ae184 | n63f9e547 | n44413675;
    assign n6767de0a  = (n248c353f)      ? `nff9e50dd
                         : (n44413675)      ? `n3689cd6a
                         :                 `n035da5bb;
    assign n87416039 = (n63f9e547)   ? `n49553e18
                         : (n44413675) ? `n37a03f75
                         :            `n696e033e;

    // ---------------- E 级：ALU ----------------
    // 新运算：instruction_encodings.v 加 ALU_XXX，integer_alu.v 加 case，这里映射。
    assign n7daff7ad = (na89ae184 | n63f9e547 | nd93bda52) ? `n3c7246d9 : `nffd41dd5;
    assign n6e8d35b2    = (n63f9e547 | nd93bda52) ? `n433bd72d : `n92326b99;
    assign nc6198961    = (n9d0a007b)          ? `n7b833d28
                     : (n5ee402d4)           ? `nbd9cb09c
                     : (n880a777b)           ? `n3442e0f3
                     :                      `n5a03c174;      // addu、访存算地址

    // ---------------- M 级：访存 ----------------
    // "满足条件才写内存"这里照样填 1，条件在加指令区的 nb2791a31 里加。
    assign n564c1937 = nd93bda52;

    // ---------------- D 级：下一条 PC ----------------
    // 新 nac635424 类也选 nc4eb35bc；比较方式加 CMP_XXX，或在加指令区直接改 n0b6ff2ba。
    assign n0a6b96be = (n0f2285d1) ? `nc4eb35bc
                  : (n4f938924)  ? `n4a7a5956
                  : (n44413675) ? `ne10e21e7
                  :            `n0728165a;
    assign nda0a4bbe = `n1d4dfca9;

    // ---------------- 冒险 ----------------
    // Tuse 取 "最早用到的那一级 "；字段存在不代表会读。
    assign n7e8dd67b = (n0f2285d1 | n4f938924)                           ? `nf3890b14
                   : (n248c353f | na89ae184 | n63f9e547 | nd93bda52)           ? `nd3c2bbd4
                   :                                              `nbcaf8814;
    assign n6426f39c = (n0f2285d1)                                   ? `nf3890b14
                   : (n248c353f)                                   ? `nd3c2bbd4
                   : (nd93bda52)                                    ? `na71445f8
                   :                                              `nbcaf8814;
    // Tnew：在 E 级时还要几拍出结果。
    assign n451e89df    = (n63f9e547)                                     ? 2'b10
                   : (n248c353f | na89ae184 | n44413675)                 ? 2'b1
                   :                                              2'b0;

    // ---------------- 特殊指令编号 ----------------
    // 平时为 0。行为特殊的新指令编 1、2、3…，加指令区用 n3f11e108/e/m/w 判断。
    // 例：assign nec6b6fd4 = is_bxxal ? 4'd1 : is_lwxx ? 4'd2 : 4'd0;
    assign nec6b6fd4 = 4'b0;
endmodule
