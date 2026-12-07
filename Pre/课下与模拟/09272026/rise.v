`timescale 1ns / 1ps
module rise (
    input      [31:0] in,
    output reg [31:0] out,
    output reg [ 3:0] len,
    output reg [ 2:0] pos
);
    integer i, last, cur, tempBest, s;
    always @(*) begin
        last = 0;
        tempBest = 0;
        s = 0;

        for (i = 1; i < 8; i = i + 1) begin
            if (in[i*4+:4] > in[i*4-4+:4]) begin
                // 继续上升，不做处理
            end else begin
                cur = i - last;

                if (cur > tempBest) begin
                    tempBest = cur;
                    s = last;
                end

                last = i;
            end
        end

        // 检查最后一个上升段
        cur = 8 - last;
        if (cur > tempBest) begin
            tempBest = cur;
            s = last;
        end
        
    end

endmodule
