module counting (
    input wire [1:0] num,
    input wire clk,
    output wire ans
);
    reg [2:0] state;
    initial begin
        state = 0;
    end
    assign ans = (state == 3);
    always @(posedge clk) begin
        if (state == 0) begin
            if (num == 1) begin
                state <= 1;
            end else begin
                state <= 0;
            end
        end else if (state == 1) begin
            if (num == 1) begin
                state <= 1;
            end else if (num == 2) begin
                state <= 2;
            end else if (num == 3) begin
                state <= 0;
            end
        end else if (state == 2) begin
            if (num == 1) begin
                state <= 1;
            end else if (num == 2) begin
                state <= 2;
            end else if (num == 3) begin
                state <= 3;
            end
        end else if (state == 3) begin
            if (num == 1) begin
                state <= 1;
            end else if (num == 2) begin
                state <= 0;
            end else if (num == 3) begin
                state <= 3;
            end
        end
    end
endmodule
