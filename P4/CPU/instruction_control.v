// co_instruction_control：纯组合控制器，nc50ebd41/nd8c2c452 → "这条指令想做什么"（无级后缀 = 静态意图）。
// 单周期只例化一份。
//
// 考场加一条指令：
//   1. instruction_encodings.v 加 nc50ebd41 / nd8c2c452 宏
//   2. 这里加 wire is_xxx
//   3. 逐列填（没填的列 = 默认：不写寄存器、不写内存、顺序执行、不读寄存器…）
//   4. 行为特殊的（条件写、条件跳、看数据才知道写谁…）：最后给它一个 nf2ab0ac6 编号，
//      再到 mips.v 末尾"考场加指令区"按 nf2ab0ac6 改对应的钩子
`include "instruction_encodings.v"
module co_instruction_control (
    input  wire [31:0] co_instruction_word,
    // 写寄存器
    output wire       nbdad3560,
    output wire [3:0] n86c9d250,
    output wire [3:0] na17eb2ad,
    // ALU
    output wire [3:0] na3a95207,
    output wire [3:0] nd7cd64b4,
    output wire [3:0] nfdce456e,
    // 访存
    output wire       n89d8032a,
    // 下一条 PC
    output wire [3:0] n68c43edf,
    output wire [3:0] nd72bfd55,
    // 特殊指令编号
    output wire [3:0] nf2ab0ac6
);
    // ---------------- 指令识别 ----------------
    // 输入整条指令：nc50ebd41/nd8c2c452 之外，REGIMM 类（bltz/bgez…）看 na9851399，COP0 类看 nf5ff5979
    wire [5:0] nc50ebd41 = co_instruction_word[31:26];
    wire [4:0] nf5ff5979     = co_instruction_word[25:21];
    wire [4:0] na9851399     = co_instruction_word[20:16];
    wire [5:0] nd8c2c452  = co_instruction_word[5:0];

    wire n8f4a254d = (nc50ebd41 == `n6bd6fae3);

    wire n4f79575b = n8f4a254d & ((nd8c2c452 == `n99fff27e) | (nd8c2c452 == `n07cba347));   // add 当 addu
    wire nccc2b750 = n8f4a254d & ((nd8c2c452 == `ne6b5854d) | (nd8c2c452 == `n4810bda6));   // sub 当 subu
    wire n3d1ec8a3   = n8f4a254d & (nd8c2c452 == `nc68f082c);

    wire n0a196494 = (nc50ebd41 == `n31288d1d);
    wire ndfa1ef85 = (nc50ebd41 == `ne7d3ae02);
    wire n7dd7085e  = (nc50ebd41 == `nbe91a3e7);
    wire nab52b63b  = (nc50ebd41 == `n4330155b);
    wire n45dc2de9 = (nc50ebd41 == `n5783e58b);
    wire na93b51a0 = (nc50ebd41 == `n3f3bb65e);
    // ---- 考场新指令 ----

    // 分组：下面各列尽量用组名，新指令先看能不能并进某一组
    wire n26703d76 = n4f79575b | nccc2b750;   // nfb237e8f ← nf5ff5979 n9b171e93 na9851399
    wire n5b828df8 = n0a196494 | ndfa1ef85;     // na9851399 ← nf5ff5979 n9b171e93 imm
    wire ncea3a5da   = n7dd7085e;
    wire n90202cbe  = nab52b63b;
    wire nc6c22a84 = n45dc2de9;

    // ---------------- 写寄存器 ----------------
    // "满足条件才写"这里照样填 1，条件在加指令区的 nbdad3560 里加。
    assign nbdad3560        = n26703d76 | n5b828df8 | ncea3a5da | na93b51a0;
    assign n86c9d250  = (n26703d76)      ? `nc46fc6cc
                         : (na93b51a0)      ? `n6145a938
                         :                 `n41928ccd;
    assign na17eb2ad = (ncea3a5da)   ? `nc848559b
                         : (na93b51a0) ? `n7de5ee71
                         :            `n4d551395;

    // ---------------- ALU ----------------
    // 新运算：instruction_encodings.v 加 ALU_XXX，integer_alu.v 加 case，这里映射。
    assign na3a95207 = (n5b828df8 | ncea3a5da | n90202cbe) ? `n1dc3ca36 : `nce295145;
    assign nfdce456e    = (ncea3a5da | n90202cbe) ? `n970cbd70 : `n36de9659;
    assign nd7cd64b4    = (nccc2b750)          ? `ne1da17d8
                     : (n0a196494)           ? `n039b7bc7
                     : (ndfa1ef85)           ? `n0865000a
                     :                      `n9f1397aa;      // addu、访存算地址

    // ---------------- 访存 ----------------
    // "满足条件才写内存"这里照样填 1，条件在加指令区的 n89d8032a 里加。
    assign n89d8032a = n90202cbe;

    // ---------------- 下一条 PC ----------------
    // 新 n506bc96e 类也选 ncfab6adb；比较方式加 CMP_XXX，或在加指令区直接改 n7275ee82。
    assign n68c43edf = (nc6c22a84) ? `ncfab6adb
                  : (n3d1ec8a3)  ? `n9a0be7d9
                  : (na93b51a0) ? `n50172034
                  :            `ne72ff925;
    assign nd72bfd55 = `nbacab6ef;

    // ---------------- 特殊指令编号 ----------------
    // 平时为 0。行为特殊的新指令编 1、2、3…，加指令区用 nf2ab0ac6 判断。
    // 例：assign nf2ab0ac6 = is_bxxal ? 4'd1 : is_lwxx ? 4'd2 : 4'd0;
    assign nf2ab0ac6 = 4'b0;
endmodule
