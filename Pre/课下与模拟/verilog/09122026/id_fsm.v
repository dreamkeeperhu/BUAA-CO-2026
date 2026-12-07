module id_fsm (
    input clk,
    input [7:0] char,
    output reg out
);

    integer state;

    initial begin
        state = 0;
        out   = 0;
    end

    always @(posedge clk) begin
        if ((char >= "a" && char <= "z") || (char >= "A" && char <= "Z")) begin
            state <= 1;
            out   <= 0;
        end else if (char >= "0" && char <= "9") begin
            if (state == 1) out <= 1;
            else out <= 0;
        end else begin
            state <= 0;
            out   <= 0;
        end
    end

endmodule
