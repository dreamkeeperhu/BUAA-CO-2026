`include "fa8a50335.v"
module nb8c75360 (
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
