// CMP：D 级 nbab5f49f 类比较，纯组合，n9f5e0262 选比较方式（见 instruction_encodings.v 的 CMP_*）。n8d136a39 = nf753be3e 的值，nbab5f49f = nf9360140 的值（都已转发）。
// 加比较方式：instruction_encodings.v 加 CMP_XXX，这里加一个 case，instruction_control.v 的 nbe193240 把 is_xxx 映射过去。
`include "instruction_encodings.v"
module co_branch_compare (
    input  wire [31:0] n8d136a39,
    input  wire [31:0] nbab5f49f,
    input  wire [ 3:0] n9f5e0262,
    output reg         n6a4d17f5
);
    always @(*) begin
        case (n9f5e0262)
            `ndb5d81d6: n6a4d17f5 = (n8d136a39 == nbab5f49f);
            `n996381c8: n6a4d17f5 = (n8d136a39 != nbab5f49f);
            default: n6a4d17f5 = 1'h0;
        endcase
    end
endmodule
