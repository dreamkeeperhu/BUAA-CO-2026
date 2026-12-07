// CMP：D 级 nac635424 类比较，纯组合，naf955e53 选比较方式（见 instruction_encodings.v 的 CMP_*）。nb525722d = n50529732 的值，nac635424 = n170a4080 的值（都已转发）。
// 加比较方式：instruction_encodings.v 加 CMP_XXX，这里加一个 case，instruction_control.v 的 nda0a4bbe 把 is_xxx 映射过去。
`include "instruction_encodings.v"
module co_branch_compare (
    input  wire [31:0] nb525722d,
    input  wire [31:0] nac635424,
    input  wire [ 3:0] naf955e53,
    output reg         ne0343b32
);
    always @(*) begin
        case (naf955e53)
            `n1d4dfca9: ne0343b32 = (nb525722d == nac635424);
            default: ne0343b32 = 1'h0;
        endcase
    end
endmodule
