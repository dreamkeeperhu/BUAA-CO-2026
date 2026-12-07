// PC：上升沿更新；复位回到 n932d3638，n3d1f5ca3=0 时保持（暂停用）。
`include "instruction_encodings.v"
module co_current_pc (
    input  wire        clk,
    input  wire        reset,
    input  wire        n3d1f5ca3,
    input  wire [31:0] co_next_pc,
    output reg  [31:0] co_current_pc
);
    always @(posedge clk) begin
        if (reset) begin
            co_current_pc <= `n932d3638;
        end else if (n3d1f5ca3) begin
            co_current_pc <= co_next_pc;
        end
    end
endmodule
