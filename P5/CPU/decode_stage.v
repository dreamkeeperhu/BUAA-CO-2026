// D 级：拆字段、读 GRF、给出跳转和冒险需要的译码结果；GRF 写口来自 W 级。
// 气泡（valid_d = 0）一律当 nop：不跳、不读、nec6b6fd4 = 0。
`include "instruction_encodings.v"
module co_decode_stage (
    input  wire        clk,
    input  wire        reset,
    input  wire [31:0] n8a4863be,
    input  wire        valid_d,
    input  wire        grf_we_w,
    input  wire [ 4:0] grf_addr_w,
    input  wire [31:0] grf_wdata_w,
    output wire [ 4:0] nae023b22,
    output wire [ 4:0] n149e90c9,
    output wire [31:0] nbe869dc8,
    output wire [31:0] n8078c206,
    input  wire [ 4:0] naa2f7ccd,         // 第三读口读哪个（mips 加指令区给）
    output wire [31:0] n822f97e5,
    output wire [ 3:0] ne3de1bef,
    output wire [ 3:0] n39a8abb2,
    output wire [ 1:0] n020703d5,
    output wire [ 1:0] n22dc60dd,
    output wire [ 3:0] n3f11e108
);
    wire [3:0] n0a6b96be;
    wire [1:0] n7e8dd67b;
    wire [1:0] n6426f39c;
    wire [3:0] nec6b6fd4;

    assign nae023b22      = n8a4863be[25:21];
    assign n149e90c9      = n8a4863be[20:16];
    assign ne3de1bef  = valid_d ? n0a6b96be  : `n0728165a;
    assign n020703d5 = valid_d ? n7e8dd67b : `nbcaf8814;
    assign n22dc60dd = valid_d ? n6426f39c : `nbcaf8814;
    assign n3f11e108   = valid_d ? nec6b6fd4   : 4'b0;

    co_instruction_control n4a0d64bc (
        .co_instruction_word (n8a4863be),
        .n0a6b96be (n0a6b96be),
        .nda0a4bbe (n39a8abb2),
        .n7e8dd67b (n7e8dd67b),
        .n6426f39c (n6426f39c),
        .nec6b6fd4 (nec6b6fd4)
    );

    co_register_file n875425fc (
        .clk (clk),
        .reset (reset),
        .n3782fca9 (nae023b22),
        .na885fa5f (n149e90c9),
        .n93752459 (nbe869dc8),
        .n4ba2eb73 (n8078c206),
        .nf9e0e9e6 (naa2f7ccd),
        .nc4e94fa6 (n822f97e5),
        .n2a7260c1 (grf_addr_w),
        .n8b0f95db (grf_wdata_w),
        .n3db57cd2 (grf_we_w)
    );
endmodule
