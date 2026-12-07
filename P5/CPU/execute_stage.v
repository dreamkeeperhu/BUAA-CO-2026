// E 级：按 n04c44f49 译码，扩展立即数、选 ALU 第二操作数并运算。输入的 nc6a8b675 / n6770e0d4 已经过转发。
`include "instruction_encodings.v"
module co_execute_stage (
    input  wire [31:0] n04c44f49,
    input  wire [31:0] nc6a8b675,
    input  wire [31:0] n6770e0d4,
    output wire [31:0] alu_out_e
);
    wire [3:0]  n6e8d35b2;
    wire [3:0]  n7daff7ad;
    wire [3:0]  nc6198961;
    wire [15:0] n7a0e48fa = n04c44f49[15:0];
    wire [31:0] n9abd0a9f;
    wire [31:0] nc16409f5;

    co_instruction_control n4a0d64bc (
        .co_instruction_word (n04c44f49),
        .n6e8d35b2 (n6e8d35b2),
        .n7daff7ad (n7daff7ad),
        .nc6198961 (nc6198961)
    );

    assign n9abd0a9f = (n6e8d35b2 == `n433bd72d) ? {{16{n7a0e48fa[15]}}, n7a0e48fa} : {16'h0, n7a0e48fa};
    assign nc16409f5 = (n7daff7ad == `n3c7246d9) ? n9abd0a9f : n6770e0d4;

    co_integer_alu n1b09b03e (
        .nb525722d (nc6a8b675),
        .nac635424 (nc16409f5),
        .naf955e53 (nc6198961),
        .n7f78e44b (alu_out_e)
    );
endmodule
