module code (
    input Clk,
    input Reset,
    input Slt,
    input En,
    output reg [63:0] Output0,
    output reg [63:0] Output1
);

    integer state;

    initial begin
        state   = 0;
        Output0 = 0;
        Output1 = 0;
    end

    always @(posedge Clk) begin
        if (Reset) begin
            Output0 <= 0;
            Output1 <= 0;
            state   <= 0;
        end else if (En) begin
            if (Slt == 0) begin
                Output0 <= Output0 + 1;
            end else begin
                if (state == 3) begin
                    Output1 <= Output1 + 1;
                    state   <= 0;
                end else begin
                    state <= state + 1;
                end
            end
        end
    end

endmodule
