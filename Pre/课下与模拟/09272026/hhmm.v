`timescale 1ns / 1ps
module hhmm (
    input            clk,
    input            reset,
    input      [7:0] in,
    output reg       hit,
    output reg [7:0] cnt
);
    reg [4:0] state;
    integer num;
    always @(posedge clk) begin
        if (reset) begin
            hit   <= 0;
            cnt   <= 0;
            state <= 0;
            num   <= 0;
        end else begin
            hit <= 0;
            if (state == 0) begin
                if ("0" <= in && in <= "9") begin
                    state <= 1;
                    num   <= in - "0";
                end else begin
                    state <= 0;
                end
            end else if (state == 1) begin
                if ("0" <= in && in <= "9") begin
                    if (num * 10 + in - "0" <= 23) begin
                        state <= 2;
                        num   <= in - "0";
                    end else begin
                        state <= 6;
                        num   <= in - "0";
                    end
                end else begin
                    state <= 0;
                end
            end else if (state == 2) begin
                if (in == ":") begin
                    state <= 3;
                end else if("0" <= in && in <= "9")begin
                    state <= 6;
                end else begin
                    state <= 0;
                end
            end else if (state == 3) begin
                if ("0" <= in && in <= "9") begin
                    state <= 4;
                    num   <= in - "0";
                end else begin
                    state <= 0;
                end
            end else if (state == 4) begin
                if ("0" <= in && in <= "9") begin
                    if (num * 10 + in - "0" <= 59) begin
                        hit <= 1;
                        cnt <= cnt + 1;
                    end
                    if (num * 10 + in - "0" <= 23) begin
                        state <= 2;
                        num   <= in - "0";
                    end else begin
                        num   <= in - "0";
                        state <= 6;
                    end
                end else begin
                    state <= 0;
                end
            end else if (state == 6) begin
                if ("0" <= in && in <= "9") begin
                    state <= 6;
                end else begin
                    state <= 0;
                end
            end else begin
                state <= 0;
            end
        end
    end
endmodule
