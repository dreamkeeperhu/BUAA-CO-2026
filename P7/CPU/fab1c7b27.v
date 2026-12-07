`include "f78401b62.v"
module n39bb8a73 (
    input  wire        clk,
    input  wire        reset,
    input  wire        n56af16b8,
    input  wire [31:0] n5cd5ebc9,
    output reg  [31:0] n39bb8a73
);
    always @(posedge clk) begin
        if (reset) begin
            n39bb8a73 <= `n9749e992;
        end else if (n56af16b8) begin
            n39bb8a73 <= n5cd5ebc9;
        end
    end
endmodule
