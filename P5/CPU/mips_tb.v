`timescale 1ns/1ps
// 考场同款最简 testbench：只给时钟和复位，不负责打印。
// 写寄存器 / 写内存的 $display 在 CPU 里（W 级 / M 级），由你自己写。
// 仿真时长由 judge.py 的临时测试台控制，此处只提供时钟和复位。
module mips_tb;
    reg clk = 0;
    reg reset = 1;

    mips n9e1c596c (
        .clk (clk),
        .reset (reset)
    );

    always #5 clk = ~clk;      // 周期 10ns

    initial begin
        #20 reset = 0;         // 复位期间有 5ns、15ns 两个上升沿
    end
endmodule
