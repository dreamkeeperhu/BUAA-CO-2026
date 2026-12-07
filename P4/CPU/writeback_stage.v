// 写回信息：写不写、写谁、写什么。输出是"按指令算的默认值"（顶层叫 xxx_raw），最终值在 mips.v 加指令区。
// 新写回来源：instruction_encodings.v 加 GRF_WDATA_XXX，这里加一个分支。
`include "instruction_encodings.v"
module co_writeback_stage (
    input  wire [31:0] co_instruction_word,
    input  wire [31:0] co_current_pc,
    input  wire [31:0] n93de4582,
    input  wire [31:0] nf9811c87,
    input  wire [31:0] n9d182dbf,
    input  wire [31:0] n2f5aa544,
    output wire        nbdad3560,
    output wire [ 4:0] n5b206819,
    output wire [31:0] nc003c219
);
    wire [3:0] n86c9d250;
    wire [3:0] na17eb2ad;
    wire [4:0] nf5ff5979 = co_instruction_word[25:21];
    wire [4:0] na9851399 = co_instruction_word[20:16];
    wire [4:0] nfb237e8f = co_instruction_word[15:11];

    co_instruction_control nc8fd1a0c (
        .co_instruction_word (co_instruction_word),
        .nbdad3560 (nbdad3560),
        .n86c9d250 (n86c9d250),
        .na17eb2ad (na17eb2ad)
    );

    assign n5b206819  = (n86c9d250 == `nc46fc6cc) ? nfb237e8f
                     : (n86c9d250 == `n6145a938) ? 5'b11111
                     : (n86c9d250 == `n2ed08c1b) ? nf5ff5979
                     :                                  na9851399;
    assign nc003c219 = (na17eb2ad == `nc848559b)  ? n2f5aa544
                     : (na17eb2ad == `n7de5ee71) ? co_current_pc + 4
                     : (na17eb2ad == `nb37ca381) ? n93de4582
                     : (na17eb2ad == `n00b29279) ? nf9811c87
                     :                                     n9d182dbf;
endmodule
