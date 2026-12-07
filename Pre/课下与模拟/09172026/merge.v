`timescale 1ns/1ps
module merge(
    input  [31:0] in,
    output reg [31:0] out,
    output reg [7:0]  score
);

    integer i;

    always @(*) begin
        out   = 32'b0;
        score = 8'b0;
        // TODO
    end

endmodule
