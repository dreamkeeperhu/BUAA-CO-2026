`include "fa8a50335.v"
module n24851990 (
    input  wire        clk,
    input  wire        reset,
    input  wire        n59d99b0b,
    input  wire [31:0] nce8363a0,
    output reg  [31:0] n24851990
);
    always @(posedge clk) begin
        if (reset) begin
            n24851990 <= `n28d0d52a;
        end else if (n59d99b0b) begin
            n24851990 <= nce8363a0;
        end
    end
endmodule
