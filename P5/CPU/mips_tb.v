`timescale 1ns/1ps

module mips_tb;
    reg clk = 0;
    reg reset = 1;

    mips n9e1c596c (
        .clk(clk),
        .reset(reset)
    );

    always #5 clk = ~clk;

    initial begin
        #20 reset = 0;
    end
endmodule
