// D 级：拆字段、读 GRF、给出跳转和冒险需要的译码结果；GRF 写口来自 W 级。
// 气泡（valid_d = 0）一律当 nop：不跳、不读、n335aaba7 = 0、不报异常。
// 异常：F 级带来的标签优先；再查 RI、n8e93ed7c。
`include "instruction_encodings.v"
module co_decode_stage (
    input  wire        clk,
    input  wire        reset,
    input  wire [31:0] n25d0323f,
    input  wire        valid_d,
    input  wire        grf_we_w,
    input  wire [ 4:0] grf_addr_w,
    input  wire [31:0] grf_wdata_w,
    output wire [ 4:0] nbc5be4a5,
    output wire [ 4:0] n8b5d4e06,
    output wire [31:0] n475b6c67,
    output wire [31:0] n2d81a697,
    input  wire [ 4:0] n5ab449db,         // 第三读口读哪个（mips 加指令区给）
    output wire [31:0] nf06234ec,
    output wire [ 3:0] n2fbb1fe2,
    output wire [ 3:0] nac40730c,
    output wire [ 1:0] nc622cfcd,
    output wire [ 1:0] n3e679472,
    output wire        nc3e0f8f4,
    output wire [ 3:0] nf306af00,
    output wire        nc1b5a36a,
    input  wire [ 4:0] nb2299509,   // co_fetch_decode_reg 带来的（取指异常）
    output wire [ 4:0] n5fe740d7   // 加上 D 级查出的
);
    wire [3:0] n362d2a9a;
    wire [1:0] n56156055;
    wire [1:0] n4041effa;
    wire       n6e2a25b5;
    wire [3:0] n335aaba7;
    wire       nc8e83c2d;
    wire       n8e93ed7c;
    wire       n0b2a5953;

    assign nbc5be4a5      = n25d0323f[25:21];
    assign n8b5d4e06      = n25d0323f[20:16];
    assign n2fbb1fe2  = valid_d ? n362d2a9a  : `n17cf8a11;
    assign nc622cfcd = valid_d ? n56156055 : `na72c843d;
    assign n3e679472 = valid_d ? n4041effa : `na72c843d;
    assign nc3e0f8f4 = valid_d ? n6e2a25b5 : 1'h0;
    assign nf306af00   = valid_d ? n335aaba7   : 4'b0;
    assign nc1b5a36a    = valid_d & nc8e83c2d;

    assign n5fe740d7 = (!valid_d)                ? `n43388dbf
                          : (nb2299509 != 0)      ? nb2299509
                          : (!n0b2a5953 && n25d0323f != 0)  ? `n5f846d7a        // 全 0 是 nop，不算 RI
                          : (n8e93ed7c)                 ? `n8e85d468
                          :                             `n43388dbf;

    co_instruction_control n8df19f4e (
        .co_instruction_word (n25d0323f),
        .n362d2a9a (n362d2a9a),
        .nbe193240 (nac40730c),
        .n56156055 (n56156055),
        .n4041effa (n4041effa),
        .n6e2a25b5 (n6e2a25b5),
        .n335aaba7 (n335aaba7),
        .nc8e83c2d (nc8e83c2d),
        .n8e93ed7c (n8e93ed7c),
        .n0b2a5953 (n0b2a5953)
    );

    co_register_file ncde2d731 (
        .clk (clk),
        .reset (reset),
        .n2395b579 (nbc5be4a5),
        .n4dce1612 (n8b5d4e06),
        .n3fe2aa28 (n475b6c67),
        .n91915401 (n2d81a697),
        .n45e70176 (n5ab449db),
        .na1286bd3 (nf06234ec),
        .n66944adc (grf_addr_w),
        .n2a308d74 (grf_wdata_w),
        .n4221d5c8 (grf_we_w)
    );
endmodule
