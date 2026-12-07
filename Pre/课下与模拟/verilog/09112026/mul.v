`timescale 1ns / 1ps

module dotProduct(
    input  wire [31:0] vector_a,
    input  wire [31:0] vector_b,
    output wire [5:0]  result
);

integer i;
reg [31:0] matched;
reg [5:0] temp;

always @(*) begin
    matched = vector_a & vector_b;
    temp = 0;

    for (i = 0; i < 32; i = i + 1) begin
        temp = temp + matched[i];
    end
end

assign result = temp;

endmodule