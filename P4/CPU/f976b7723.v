`include "fe86ab68c.v"
module n4ee98748 (
    input  wire        clk,
    input  wire        reset,
    input  wire [31:0] n3e110ab8,
    output reg  [31:0] n4ee98748
);
    always @(posedge clk) begin
        if (reset) begin
            n4ee98748 <= `n287c8b07;
        end else begin
            n4ee98748 <= n3e110ab8;
        end
    end
endmodule
