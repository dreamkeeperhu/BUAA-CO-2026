`include "fe26ec788.v"
module nd90e24dc (
    input  wire        clk,
    input  wire        reset,
    input  wire        n3d1f5ca3,
    input  wire [31:0] n2b97b918,
    output reg  [31:0] nd90e24dc
);
    always @(posedge clk) begin
        if (reset) begin
            nd90e24dc <= `n932d3638;
        end else if (n3d1f5ca3) begin
            nd90e24dc <= n2b97b918;
        end
    end
endmodule
