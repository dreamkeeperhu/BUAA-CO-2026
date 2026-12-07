// PC：上升沿更新；复位回到 n9749e992，n56af16b8=0 时保持（暂停用）。
`include "instruction_encodings.v"
module co_current_pc (
    input  wire        clk,
    input  wire        reset,
    input  wire        n56af16b8,
    input  wire [31:0] co_next_pc,
    output reg  [31:0] co_current_pc
);
    always @(posedge clk) begin
        if (reset) begin
            co_current_pc <= `n9749e992;
        end else if (n56af16b8) begin
            co_current_pc <= co_next_pc;
        end
    end
endmodule
