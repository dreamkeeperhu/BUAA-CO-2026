module counting (
    input  [1:0] num,
    input        clk,
    output       ans
);

    reg [1:0] state;

    initial begin
        state = 0;
    end

    always @(posedge clk) begin
        if (state == 0) begin
            if (num == 1) state <= 1;
            else state <= 0;
        end else if (state == 1) begin
            if (num == 1) state <= 1;
            else if (num == 2) state <= 2;
            else state <= 0;
        end else if (state == 2) begin
            if (num == 1) state <= 1;
            else if (num == 2) state <= 2;
            else state <= 3;
        end else begin
            if (num == 1) state <= 1;
            else if (num == 2) state <= 0;
            else state <= 3;
        end
    end

    assign ans = (state == 3);

endmodule
