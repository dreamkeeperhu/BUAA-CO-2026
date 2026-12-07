// 写回信息：写不写、写谁、写什么。E/M/W 三级各例化一份，端口不带级后缀，所属级看顶层连线。
// 输出是 "按指令算的默认值 "（顶层叫 xxx_raw），最终值在 mips.v 加指令区。
// 新写回来源：def.vh 加 GRF_WDATA_XXX，这里加一个分支。
`include "instruction_encodings.v"
module co_writeback_stage (
    input  wire        n7fd971d6,
    input  wire [31:0] co_instruction_word,
    input  wire [31:0] co_current_pc,
    input  wire [31:0] n77f53680,
    input  wire [31:0] n1adc5c79,
    input  wire [31:0] n755106ad,
    input  wire [31:0] n6baaed05,
    input  wire [31:0] n1b277e74,
    output wire        n1fcfc924,
    output wire [ 4:0] ncd731886,
    output wire [31:0] n5b8825de
);
    wire       n7f2af3c2;
    wire [3:0] nddbe6a25;
    wire [3:0] n76b9ded2;
    wire [4:0] ne2481234 = co_instruction_word[25:21];
    wire [4:0] nea89b91e = co_instruction_word[20:16];
    wire [4:0] n511f60d0 = co_instruction_word[15:11];

    co_instruction_control n714e7c3f (
        .co_instruction_word (co_instruction_word),
        .n1fcfc924 (n7f2af3c2),
        .nddbe6a25 (nddbe6a25),
        .n76b9ded2 (n76b9ded2)
    );

    assign n1fcfc924    = n7fd971d6 & n7f2af3c2;
    assign ncd731886  = (nddbe6a25 == `n1f4f51f9) ? n511f60d0
                     : (nddbe6a25 == `n1f70711c) ? 5'b11111
                     : (nddbe6a25 == `nd4be3c0f) ? ne2481234
                     :                                  nea89b91e;
    assign n5b8825de = (n76b9ded2 == `n17974098)  ? n6baaed05
                     : (n76b9ded2 == `n1b60fbea) ? co_current_pc + 8
                     : (n76b9ded2 == `nc0cc9026) ? co_current_pc + 4
                     : (n76b9ded2 == `n7182dd1b) ? n77f53680
                     : (n76b9ded2 == `n5b01a3c9) ? n1adc5c79
                     : (n76b9ded2 == `n90181702) ? n1b277e74
                     :                                     n755106ad;
endmodule
