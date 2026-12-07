`include "f78401b62.v"
module ne50cbcf4 (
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
