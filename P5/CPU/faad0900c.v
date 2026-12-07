`include "fa8a50335.v"
module n1bf800df (
    input  wire [31:0] nb525722d,
    input  wire [31:0] nac635424,
    input  wire [ 3:0] naf955e53,
    output reg  [31:0] n7f78e44b
);
    integer ne521d1a6;
    integer nf4ee591c;

    always @(*) begin
        case (naf955e53)
            `n5a03c174: n7f78e44b = nb525722d + nac635424;
            `n7b833d28: n7f78e44b = nb525722d - nac635424;
            `nbd9cb09c:  n7f78e44b = nb525722d | nac635424;
            `n3442e0f3: n7f78e44b = nac635424 << 16;
            default:  n7f78e44b = 32'h0;
        endcase
    end
endmodule
