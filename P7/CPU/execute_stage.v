// E 级：按 n6abf30d2 译码，扩展立即数、选 ALU 第二操作数并运算；乘除单元也在这里。
// 输入的 n3c627373 / nd8f32d0b 已经过转发。气泡（valid_e = 0）不启动乘除，也不报异常。
// nbc8ac99e = 0 时也不启动乘除（默认：这条自己带着异常就不启动）。
// 异常：溢出 ov（add/sub/addi），na7cd0917/n7fae989b 算地址溢出 n7b7c075b/n0c2f9eed。
`include "instruction_encodings.v"
module co_execute_stage (
    input  wire        clk,
    input  wire        reset,
    input  wire [31:0] n6abf30d2,
    input  wire        valid_e,
    input  wire        nbc8ac99e,      // 0 = 这条不许启动乘除、不许写 n64f6d33a/n7891badf（顶层钩子 n2756bd93）
    input  wire [31:0] n3c627373,
    input  wire [31:0] nd8f32d0b,
    output wire [31:0] alu_out_e,   // E 级结果（ALU 或 n64f6d33a/n7891badf，看 n4c8b47b0）
    output wire [31:0] n91f94392,        // 当前 n64f6d33a / n7891badf（给加指令区用）
    output wire [31:0] n904c2213,
    output wire        co_start_multiply_divide,
    output wire        co_multiply_divide_busy,
    output wire        n3fa34b46,
    output wire        n1eb2b2fa,
    output wire        n056046d3
);
    wire [3:0]  n705d2599;
    wire [3:0]  n1dc6688a;
    wire [3:0]  nfe46dc5e;
    wire [3:0]  n47377a1c;
    wire [3:0]  n4c8b47b0;
    wire [15:0] nb601d985 = n6abf30d2[15:0];
    wire [31:0] n3e4b13d5;
    wire [31:0] n12b353dd;
    wire [31:0] nfd5fcab7;
    wire        n469307a5;
    wire        na7cd0917;
    wire        n7fae989b;
    wire [32:0] n2e056a21;   // 33 位加减，最高两位不同就是溢出

    co_instruction_control n8df19f4e (
        .co_instruction_word (n6abf30d2),
        .n705d2599 (n705d2599),
        .n1dc6688a (n1dc6688a),
        .nfe46dc5e (nfe46dc5e),
        .n47377a1c (n47377a1c),
        .n4c8b47b0 (n4c8b47b0),
        .n469307a5 (n469307a5),
        .na7cd0917 (na7cd0917),
        .n7fae989b (n7fae989b)
    );

    assign n3e4b13d5 = (n705d2599 == `nbcdb31fb) ? {{16{nb601d985[15]}}, nb601d985} : {16'h0, nb601d985};
    assign n12b353dd = (n1dc6688a == `nb437ee01) ? n3e4b13d5 : nd8f32d0b;

    assign n2e056a21      = (nfe46dc5e == `n017797cb) ? {n3c627373[31], n3c627373} - {n12b353dd[31], n12b353dd}
                  :                        {n3c627373[31], n3c627373} + {n12b353dd[31], n12b353dd};
    assign n3fa34b46   = valid_e && n469307a5 && (n2e056a21[32] != n2e056a21[31]);
    assign n1eb2b2fa = valid_e && na7cd0917   && (n2e056a21[32] != n2e056a21[31]);
    assign n056046d3 = valid_e && n7fae989b  && (n2e056a21[32] != n2e056a21[31]);

    co_integer_alu nea497106 (
        .n8d136a39 (n3c627373),
        .nbab5f49f (n12b353dd),
        .n9f5e0262 (nfe46dc5e),
        .n85af495b (nfd5fcab7)
    );

    co_multiply_divide_unit ne1e47fac (
        .clk (clk),
        .reset (reset),
        .n8d136a39 (n3c627373),
        .nbab5f49f (nd8f32d0b),
        .n9f5e0262 ((valid_e && nbc8ac99e) ? n47377a1c : `ndf3c7fd2),
        .n974274df (co_start_multiply_divide),
        .n0b2846bc (co_multiply_divide_busy),
        .n9d018261 (n91f94392),
        .n49445946 (n904c2213)
    );

    assign alu_out_e = (n4c8b47b0 == `n4dbada3b) ? n91f94392
                     : (n4c8b47b0 == `naf9a2fb1) ? n904c2213
                     :                            nfd5fcab7;
endmodule
