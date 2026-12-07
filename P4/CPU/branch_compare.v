// CMP：n506bc96e 类比较，纯组合，n9b171e93 选比较方式（见 instruction_encodings.v 的 CMP_*）。n6b717253 = nf5ff5979 的值，n506bc96e = na9851399 的值。
// 加比较方式：instruction_encodings.v 加 CMP_XXX，这里加一个 case，instruction_control.v 的 nd72bfd55 把 is_xxx 映射过去。
`include "instruction_encodings.v"
module co_branch_compare (
    input  wire [31:0] n6b717253,
    input  wire [31:0] n506bc96e,
    input  wire [ 3:0] n9b171e93,
    output reg         nde9790f8
);
    always @(*) begin
        case (n9b171e93)
            `nbacab6ef: nde9790f8 = (n6b717253 == n506bc96e);
            default: nde9790f8 = 1'h0;
        endcase
    end
endmodule
