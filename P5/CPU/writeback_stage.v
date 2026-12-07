// 写回信息：写不写、写谁、写什么。E/M/W 三级各例化一份，端口不带级后缀，所属级看顶层连线。
// 输出是 "按指令算的默认值 "（顶层叫 xxx_raw），最终值在 mips.v 加指令区。
// 新写回来源：instruction_encodings.v 加 GRF_WDATA_XXX，这里加一个分支。
`include "instruction_encodings.v"
module co_writeback_stage (
    input  wire        n9a45e36e,
    input  wire [31:0] co_instruction_word,
    input  wire [31:0] co_current_pc,
    input  wire [31:0] n93752459,
    input  wire [31:0] n4ba2eb73,
    input  wire [31:0] n407c7bb7,
    input  wire [31:0] n71cff8c7,
    input  wire [31:0] n6271c382,
    output wire        nb8891b01,
    output wire [ 4:0] ndd032bf6,
    output wire [31:0] n14e66ea8
);
    wire       n3db57cd2;
    wire [3:0] n6767de0a;
    wire [3:0] n87416039;
    wire [4:0] n50529732 = co_instruction_word[25:21];
    wire [4:0] n170a4080 = co_instruction_word[20:16];
    wire [4:0] n70d14ccb = co_instruction_word[15:11];

    co_instruction_control n4a0d64bc (
        .co_instruction_word (co_instruction_word),
        .nb8891b01 (n3db57cd2),
        .n6767de0a (n6767de0a),
        .n87416039 (n87416039)
    );

    assign nb8891b01    = n9a45e36e & n3db57cd2;
    assign ndd032bf6  = (n6767de0a == `nff9e50dd) ? n70d14ccb
                     : (n6767de0a == `n3689cd6a) ? 5'b11111
                     : (n6767de0a == `n7c9e812e) ? n50529732
                     :                                  n170a4080;
    assign n14e66ea8 = (n87416039 == `n49553e18)  ? n71cff8c7
                     : (n87416039 == `n37a03f75) ? co_current_pc + 8
                     : (n87416039 == `ne4518a9f) ? co_current_pc + 4
                     : (n87416039 == `n71b9cea7) ? n93752459
                     : (n87416039 == `n1c2d7588) ? n4ba2eb73
                     : (n87416039 == `n4884b359) ? n6271c382
                     :                                     n407c7bb7;
endmodule
