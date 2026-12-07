// F/D 流水寄存器：保存 co_current_pc、co_instruction_word、n7fd971d6。
// 优先级：同步 reset > n063a28f0 > n3d1f5ca3 > 保持。
module co_fetch_decode_reg (
    input  wire        clk,
    input  wire        reset,
    input  wire        n063a28f0,
    input  wire        n3d1f5ca3,
    input  wire [31:0] co_fetch_pc,
    input  wire [31:0] co_fetch_instruction,
    input  wire        n671c90d0,
    output reg  [31:0] pc_d,
    output reg  [31:0] n14ea1ec9,
    output reg         valid_d
);
    always @(posedge clk) begin
        if (reset || n063a28f0) begin
            pc_d    <= 0;
            n14ea1ec9 <= 0;
            valid_d <= 0;
        end else if (n3d1f5ca3) begin
            pc_d    <= co_fetch_pc;
            n14ea1ec9 <= co_fetch_instruction;
            valid_d <= n671c90d0;
        end
    end
endmodule
