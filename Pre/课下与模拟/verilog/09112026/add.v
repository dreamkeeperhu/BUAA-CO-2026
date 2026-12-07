module accumulator(
    input clk,
    input rst_n,
    input [7:0] data_in,
    output reg [8:0] data_out,
    output reg valid_out
);

reg [8:0] sum;
reg state;

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        sum <= 0;
        state <= 0;
        data_out <= 0;
        valid_out <= 0;
    end
    else begin
        if (state == 0) begin
            sum <= data_in;
            state <= 1;
            valid_out <= 0;
        end
        else begin
            data_out <= sum + data_in;
            valid_out <= 1;
            state <= 0;
        end
    end
end

endmodule