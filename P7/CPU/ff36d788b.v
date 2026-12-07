`include "f78401b62.v"
module nb461cc3e (
    input  wire [31:0] n8d136a39,
    input  wire [31:0] nbab5f49f,
    input  wire [ 3:0] n9f5e0262,
    output reg  [31:0] n85af495b
);
    integer n14867eb4;
    integer n9eb6cc3b;

    always @(*) begin
        case (n9f5e0262)
            `n562119fc: n85af495b = n8d136a39 + nbab5f49f;
            `n017797cb: n85af495b = n8d136a39 - nbab5f49f;
            `n08b2e104:  n85af495b = n8d136a39 | nbab5f49f;
            `n3471b6c0: n85af495b = nbab5f49f << 16;
            `nf6aab96b: n85af495b = n8d136a39 & nbab5f49f;
            `n1f1ecd18: n85af495b = ($signed(n8d136a39) < $signed(nbab5f49f)) ? 1 : 0;
            `nede42e00: n85af495b = (n8d136a39 < nbab5f49f) ? 1 : 0;
            default:  n85af495b = 32'h0;
        endcase
    end
endmodule
