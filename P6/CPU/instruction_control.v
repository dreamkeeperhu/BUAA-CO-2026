// co_instruction_control：纯组合控制器，n68f6202f/nc871eca9 → "这条指令想做什么 "（无级后缀 = 静态意图）。
// 分布式译码：D/E/M/W 各级都例化一份，只接自己用得到的输出。
//
// 考场加一条指令：
//   1. def.vh 加 n68f6202f / nc871eca9 宏
//   2. 这里加 wire is_xxx
//   3. 逐列填（没填的列 = 默认：不写寄存器、不写内存、顺序执行、不读寄存器…）
//   4. 行为特殊的（条件写、条件跳、看数据才知道写谁…）：最后给它一个 n2a216568 编号，
//      再到 mips.v 末尾"考场加指令区"按 itype_x 改对应的钩子
`include "instruction_encodings.v"
module co_instruction_control (
    input  wire [31:0] co_instruction_word,
    // 写寄存器
    output wire       n1fcfc924,
    output wire [3:0] nddbe6a25,
    output wire [3:0] n76b9ded2,
    // E 级
    output wire [3:0] n9d3a2cc0,
    output wire [3:0] nad5844b1,
    output wire [3:0] ne4e964e6,
    output wire [3:0] n51d18e37,
    output wire [3:0] n483210d3,
    // M 级
    output wire       n93d34310,
    output wire [3:0] n04fb6848,
    // D 级
    output wire [3:0] nef672780,
    output wire [3:0] nee0ae05e,
    // 冒险
    output wire [1:0] n7c903ace,
    output wire [1:0] n8b4afaaf,
    output wire [1:0] n607b0dc5,
    output wire       n95f50025,
    // 特殊指令编号
    output wire [3:0] n2a216568
);
    // ---------------- 指令识别 ----------------
    // 输入整条指令：n68f6202f/nc871eca9 之外，REGIMM 类（bltz/bgez…）看 nea89b91e，COP0 类看 ne2481234
    wire [5:0] n68f6202f = co_instruction_word[31:26];
    wire [4:0] ne2481234     = co_instruction_word[25:21];
    wire [4:0] nea89b91e     = co_instruction_word[20:16];
    wire [5:0] nc871eca9  = co_instruction_word[5:0];

    wire n80d25104 = (n68f6202f == `nd765bd3a);

    wire ncefb1348  = n80d25104 & ((nc871eca9 == `n52e6806b) | (nc871eca9 == `n4a89e2ec));   // add 当 addu
    wire n3f755b2d  = n80d25104 & ((nc871eca9 == `n02cc0437) | (nc871eca9 == `n68fadcd5));   // sub 当 subu
    wire n77839c9a   = n80d25104 & (nc871eca9 == `nccaa2d61);
    wire nc6d1f997    = n80d25104 & (nc871eca9 == `ne5fa3f2b);
    wire n12e49807   = n80d25104 & (nc871eca9 == `n682c53eb);
    wire n91d3b1ab  = n80d25104 & (nc871eca9 == `n50935f96);
    wire n4e1eb404    = n80d25104 & (nc871eca9 == `n1a34e6fe);
    wire nf29e3497  = n80d25104 & (nc871eca9 == `n25612776);
    wire n1dc6c1a0 = n80d25104 & (nc871eca9 == `n7d96ea05);
    wire n4441bb64   = n80d25104 & (nc871eca9 == `n31928f88);
    wire n301ddfc1  = n80d25104 & (nc871eca9 == `nd1593ef9);
    wire nc85d70d4  = n80d25104 & (nc871eca9 == `n2b3b7738);
    wire n8d8c6feb  = n80d25104 & (nc871eca9 == `n361a5e59);
    wire n36bf9948  = n80d25104 & (nc871eca9 == `ned6162fb);
    wire nf11e3d7e  = n80d25104 & (nc871eca9 == `n344253ce);

    wire nd3a4fffa = (n68f6202f == `nb9444aaa);
    wire n04596c30 = (n68f6202f == `na3952c4a);
    wire n2e6ecc01  = (n68f6202f == `n575ffcf9);
    wire n627de1e6  = (n68f6202f == `ndc2cefc5);
    wire n9db23623   = (n68f6202f == `n71eea4bb);
    wire na7f3d6c7   = (n68f6202f == `n4715d253);
    wire n2090d92f   = (n68f6202f == `nf968a0c4);
    wire n2f4b6342   = (n68f6202f == `n4243db99);
    wire n1d5b683f   = (n68f6202f == `n10f3f59a);
    wire n7dfa056b   = (n68f6202f == `n959e9f9f);
    wire ned7ea0ea  = (n68f6202f == `nbba499e9);
    wire n4375ebd6  = (n68f6202f == `nc3567ef2);
    wire naa9a1406  = (n68f6202f == `n255d7f30);
    // ---- 考场新指令 ----

    // 分组：下面各列尽量用组名，新指令先看能不能并进某一组
    wire n8829ca06 = ncefb1348 | n3f755b2d | n77839c9a | nc6d1f997 | n12e49807 | n91d3b1ab;   // n511f60d0 ← ne2481234 n293b1d47 nea89b91e
    wire ndc97b861 = nd3a4fffa | n04596c30 | n2e6ecc01 | n627de1e6;                     // nea89b91e ← ne2481234 n293b1d47 imm
    wire nfe7cc791   = n9db23623 | na7f3d6c7 | n2090d92f;
    wire nc12a8140  = n2f4b6342 | n1d5b683f | n7dfa056b;
    wire nef87295b     = nf29e3497 | n1dc6c1a0 | n4441bb64 | n301ddfc1;                   // 启动乘除
    wire ne12799b7     = n36bf9948 | nf11e3d7e;
    wire n03cfcefa     = nc85d70d4 | n8d8c6feb;
    wire nd3ba9e17 = ned7ea0ea | n4375ebd6;

    // ---------------- 写寄存器 ----------------
    // "满足条件才写"这里照样填 1，条件在加指令区的 grf_we_x 里加。
    assign n1fcfc924        = n8829ca06 | ndc97b861 | nfe7cc791 | n03cfcefa | naa9a1406;
    assign nddbe6a25  = (n8829ca06 | n03cfcefa) ? `n1f4f51f9
                         : (naa9a1406)      ? `n1f70711c
                         :                 `n10e33a2a;
    assign n76b9ded2 = (nfe7cc791)   ? `n17974098
                         : (naa9a1406) ? `n1b60fbea
                         :            `n90b37fb3;

    // ---------------- E 级：ALU / MDU ----------------
    // 新运算：def.vh 加 ALU_XXX，integer_alu.v 加 case，这里映射。
    assign n9d3a2cc0 = (ndc97b861 | nfe7cc791 | nc12a8140) ? `n28db7bce : `n20ce9c49;
    assign ne4e964e6    = (nd3a4fffa | nfe7cc791 | nc12a8140) ? `n6b9b85c3 : `n5276a2ac;
    assign nad5844b1    = (n3f755b2d)          ? `nb48b64d7
                     : (n77839c9a | n04596c30) ? `n00688c42
                     : (nc6d1f997 | n2e6ecc01)   ? `n10be8f0a
                     : (n627de1e6)           ? `n929a5756
                     : (n12e49807)           ? `nc450024c
                     : (n91d3b1ab)          ? `necef1109
                     :                      `na109d517;      // addu、addi、访存算地址
    assign n51d18e37    = (nf29e3497)  ? `nbd8ad33f
                     : (n1dc6c1a0) ? `n09d03d47
                     : (n4441bb64)   ? `nf269ff6d
                     : (n301ddfc1)  ? `n7dee88a0
                     : (n36bf9948)  ? `nf5cc2118
                     : (nf11e3d7e)  ? `n944ce8c3
                     :              `nf2fe3ec1;
    assign n483210d3 = (nc85d70d4) ? `n0a4685fe
                     : (n8d8c6feb) ? `n47b38f8c
                     :             `nb9f7c406;

    // ---------------- M 级：访存 ----------------
    // "满足条件才写内存"这里照样填 1，条件在加指令区的 n4c6cd41e 里加。
    assign n93d34310 = nc12a8140;
    assign n04fb6848 = (n2090d92f | n7dfa056b) ? `n1cbcd4ed
                 : (na7f3d6c7 | n1d5b683f) ? `n49e7fc25
                 :                   `n1fee5c52;

    // ---------------- D 级：下一条 PC ----------------
    // 新 n1bf879db 类也选 na714b29b；比较方式加 CMP_XXX，或在加指令区直接改 nb1f8f466。
    assign nef672780 = (nd3ba9e17) ? `na714b29b
                  : (n4e1eb404)  ? `ndd714b67
                  : (naa9a1406) ? `n277fb7db
                  :            `nc5c7dcb0;
    assign nee0ae05e = (n4375ebd6) ? `n38111d6d : `nbd172298;

    // ---------------- 冒险 ----------------
    // Tuse 取 "最早用到的那一级 "；字段存在不代表会读。
    assign n7c903ace = (nd3ba9e17 | n4e1eb404)                           ? `nf472e36d
                   : (n8829ca06 | ndc97b861 | nfe7cc791 | nc12a8140 | nef87295b | ne12799b7) ? `nd8ea7456
                   :                                              `n8fbb7b59;
    assign n8b4afaaf = (nd3ba9e17)                                   ? `nf472e36d
                   : (n8829ca06 | nef87295b)                              ? `nd8ea7456
                   : (nc12a8140)                                    ? `nb98a5507
                   :                                              `n8fbb7b59;
    // Tnew：在 E 级时还要几拍出结果。
    assign n607b0dc5    = (nfe7cc791)                                     ? 2'b10
                   : (n8829ca06 | ndc97b861 | n03cfcefa | naa9a1406)            ? 2'b1
                   :                                              2'b0;
    // 读写 n157251cc/n5a60fd19 的指令：MDU 忙时在 D 级等
    assign n95f50025 = nef87295b | ne12799b7 | n03cfcefa;

    // ---------------- 特殊指令编号 ----------------
    // 平时为 0。行为特殊的新指令编 1、2、3…，加指令区用 n211f754b/e/m/w 判断。
    // 例：assign n2a216568 = is_bxxal ? 4'd1 : is_lwxx ? 4'd2 : 4'd0;
    assign n2a216568 = 4'b0;
endmodule
