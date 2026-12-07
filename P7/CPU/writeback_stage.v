// 写回信息：写不写、写谁、写什么。E/M/W 三级各例化一份，端口不带级后缀，所属级看顶层连线。
// 输出是 "按指令算的默认值 "（顶层叫 xxx_raw），最终值在 mips.v 加指令区。
// 新写回来源：instruction_encodings.v 加 GRF_WDATA_XXX，这里加一个分支。
`include "instruction_encodings.v"
module co_writeback_stage (
    input  wire        n5bfff5ec,
    input  wire [31:0] co_instruction_word,
    input  wire [31:0] co_current_pc,
    input  wire [31:0] n3fe2aa28,
    input  wire [31:0] n91915401,
    input  wire [31:0] n87ae0e8b,
    input  wire [31:0] n3a65072b,
    input  wire [31:0] nda7325f4,
    output wire        nf34887fe,
    output wire [ 4:0] n1050919f,
    output wire [31:0] nab546a0b
);
    wire       n4221d5c8;
    wire [3:0] na1dc4889;
    wire [3:0] n4a4664ff;
    wire [4:0] nf753be3e = co_instruction_word[25:21];
    wire [4:0] nf9360140 = co_instruction_word[20:16];
    wire [4:0] n1f61390d = co_instruction_word[15:11];

    co_instruction_control n8df19f4e (
        .co_instruction_word (co_instruction_word),
        .nf34887fe (n4221d5c8),
        .na1dc4889 (na1dc4889),
        .n4a4664ff (n4a4664ff)
    );

    assign nf34887fe    = n5bfff5ec & n4221d5c8;
    assign n1050919f  = (na1dc4889 == `n4f855703) ? n1f61390d
                     : (na1dc4889 == `n4105d93c) ? 5'b11111
                     : (na1dc4889 == `n45ac5175) ? nf753be3e
                     :                                  nf9360140;
    assign nab546a0b = (n4a4664ff == `n12ae953a)  ? n3a65072b
                     : (n4a4664ff == `ne8d8b505) ? co_current_pc + 8
                     : (n4a4664ff == `n4d8b2170) ? co_current_pc + 4
                     : (n4a4664ff == `na2d2cfd0) ? n3fe2aa28
                     : (n4a4664ff == `n547242df) ? n91915401
                     : (n4a4664ff == `n1c37a0c8) ? nda7325f4
                     :                                     n87ae0e8b;
endmodule
