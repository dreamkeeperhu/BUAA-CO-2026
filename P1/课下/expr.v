module expr (
    input wire clk,
    input wire clr,
    input wire [7:0] in,
    output wire out
);
    reg [3:0] state;
    assign out = state == 1;
    always @(posedge clk or posedge clr) begin
        if (clr) begin
            state <= 0;
        end else begin
            if (state == 0) begin
                if ("0" <= in && in <= "9") begin
                    state <= 1;
                end else begin
                    state <= 3;
                end
            end else if (state == 1) begin
                if (in == "+" || in == "*") begin
                    state <= 2;
                end else begin
                    state <= 3;
                end
            end else if (state == 2) begin
                if ("0" <= in && in <= "9") begin
                    state <= 1;
                end else begin
                    state <= 3;
                end
            end else begin
                state <= 3;
            end
        end
    end
endmodule
