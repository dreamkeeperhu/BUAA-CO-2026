// PC：上升沿更新；复位回到 n287c8b07。
`include "instruction_encodings.v"
module co_current_pc (
    input  wire        clk,
    input  wire        reset,
    input  wire [31:0] co_next_pc,
    output reg  [31:0] co_current_pc
);
    always @(posedge clk) begin
        if (reset) begin
            co_current_pc <= `n287c8b07;
        end else begin
            co_current_pc <= co_next_pc;
        end
    end
endmodule
