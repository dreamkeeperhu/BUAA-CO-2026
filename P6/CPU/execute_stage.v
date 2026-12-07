// E 级：按 nb0038f1b 译码，扩展立即数、选 ALU 第二操作数并运算；乘除单元也在这里。
// 输入的 n5f770625 / nd5b96080 已经过转发。气泡（valid_e = 0）不启动乘除。
`include "instruction_encodings.v"
module co_execute_stage (
    input  wire        clk,
    input  wire        reset,
    input  wire [31:0] nb0038f1b,
    input  wire        valid_e,
    input  wire [31:0] n5f770625,
    input  wire [31:0] nd5b96080,
    output wire [31:0] alu_out_e,   // E 级结果（ALU 或 n157251cc/n5a60fd19，看 n483210d3）
    output wire [31:0] n548b1035,        // 当前 n157251cc / n5a60fd19（给加指令区用）
    output wire [31:0] nab0a7199,
    output wire        co_start_multiply_divide,
    output wire        co_multiply_divide_busy
);
    wire [3:0]  ne4e964e6;
    wire [3:0]  n9d3a2cc0;
    wire [3:0]  nad5844b1;
    wire [3:0]  n51d18e37;
    wire [3:0]  n483210d3;
    wire [15:0] n1677802e = nb0038f1b[15:0];
    wire [31:0] nac8560d4;
    wire [31:0] n13ce2608;
    wire [31:0] n430bcaf4;

    co_instruction_control n714e7c3f (
        .co_instruction_word (nb0038f1b),
        .ne4e964e6 (ne4e964e6),
        .n9d3a2cc0 (n9d3a2cc0),
        .nad5844b1 (nad5844b1),
        .n51d18e37 (n51d18e37),
        .n483210d3 (n483210d3)
    );

    assign nac8560d4 = (ne4e964e6 == `n6b9b85c3) ? {{16{n1677802e[15]}}, n1677802e} : {16'h0, n1677802e};
    assign n13ce2608 = (n9d3a2cc0 == `n28db7bce) ? nac8560d4 : nd5b96080;

    co_integer_alu nc23ad90b (
        .n0cd2beb7 (n5f770625),
        .n1bf879db (n13ce2608),
        .n293b1d47 (nad5844b1),
        .ncb9f8296 (n430bcaf4)
    );

    co_multiply_divide_unit n7e2edcb4 (
        .clk (clk),
        .reset (reset),
        .n0cd2beb7 (n5f770625),
        .n1bf879db (nd5b96080),
        .n293b1d47 (valid_e ? n51d18e37 : `nf2fe3ec1),
        .n677c97f1 (co_start_multiply_divide),
        .n8d611c00 (co_multiply_divide_busy),
        .n46887bd2 (n548b1035),
        .na859f9c4 (nab0a7199)
    );

    assign alu_out_e = (n483210d3 == `n0a4685fe) ? n548b1035
                     : (n483210d3 == `n47b38f8c) ? nab0a7199
                     :                            n430bcaf4;
endmodule
