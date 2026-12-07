// CMP：D 级 n1bf879db 类比较，纯组合，n293b1d47 选比较方式（见 def.vh 的 CMP_*）。n0cd2beb7 = ne2481234 的值，n1bf879db = nea89b91e 的值（都已转发）。
// 加比较方式：def.vh 加 CMP_XXX，这里加一个 case，instruction_control.v 的 nee0ae05e 把 is_xxx 映射过去。
`include "instruction_encodings.v"
module co_branch_compare (
    input  wire [31:0] n0cd2beb7,
    input  wire [31:0] n1bf879db,
    input  wire [ 3:0] n293b1d47,
    output reg         nf7cc9d39
);
    always @(*) begin
        case (n293b1d47)
            `nbd172298: nf7cc9d39 = (n0cd2beb7 == n1bf879db);
            `n38111d6d: nf7cc9d39 = (n0cd2beb7 != n1bf879db);
            default: nf7cc9d39 = 1'h0;
        endcase
    end
endmodule
