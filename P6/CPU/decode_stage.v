// D 级：拆字段、读 GRF、给出跳转和冒险需要的译码结果；GRF 写口来自 W 级。
// 气泡（valid_d = 0）一律当 nop：不跳、不读、n2a216568 = 0。
`include "instruction_encodings.v"
module co_decode_stage (
    input  wire        clk,
    input  wire        reset,
    input  wire [31:0] n14ea1ec9,
    input  wire        valid_d,
    input  wire        grf_we_w,
    input  wire [ 4:0] grf_addr_w,
    input  wire [31:0] grf_wdata_w,
    output wire [ 4:0] n8e7ba2df,
    output wire [ 4:0] nbd405c0b,
    output wire [31:0] n6067e5ec,
    output wire [31:0] n344d8323,
    input  wire [ 4:0] nd0102402,         // 第三读口读哪个（mips 加指令区给）
    output wire [31:0] n4dfcd6cd,
    output wire [ 3:0] n98a91920,
    output wire [ 3:0] n2b0c3f33,
    output wire [ 1:0] n1bcfb1fc,
    output wire [ 1:0] n02aad5cf,
    output wire        nc87ced0f,
    output wire [ 3:0] n211f754b
);
    wire [3:0] nef672780;
    wire [1:0] n7c903ace;
    wire [1:0] n8b4afaaf;
    wire       n95f50025;
    wire [3:0] n2a216568;

    assign n8e7ba2df      = n14ea1ec9[25:21];
    assign nbd405c0b      = n14ea1ec9[20:16];
    assign n98a91920  = valid_d ? nef672780  : `nc5c7dcb0;
    assign n1bcfb1fc = valid_d ? n7c903ace : `n8fbb7b59;
    assign n02aad5cf = valid_d ? n8b4afaaf : `n8fbb7b59;
    assign nc87ced0f = valid_d ? n95f50025 : 1'h0;
    assign n211f754b   = valid_d ? n2a216568   : 4'b0;

    co_instruction_control n714e7c3f (
        .co_instruction_word (n14ea1ec9),
        .nef672780 (nef672780),
        .nee0ae05e (n2b0c3f33),
        .n7c903ace (n7c903ace),
        .n8b4afaaf (n8b4afaaf),
        .n95f50025 (n95f50025),
        .n2a216568 (n2a216568)
    );

    co_register_file n2d1ce3f9 (
        .clk (clk),
        .reset (reset),
        .n77ea469f (n8e7ba2df),
        .n1a402db8 (nbd405c0b),
        .n77f53680 (n6067e5ec),
        .n1adc5c79 (n344d8323),
        .nbf23fde7 (nd0102402),
        .n441ab9ba (n4dfcd6cd),
        .n476cf8a1 (grf_addr_w),
        .n20d71adc (grf_wdata_w),
        .n7f2af3c2 (grf_we_w)
    );
endmodule
