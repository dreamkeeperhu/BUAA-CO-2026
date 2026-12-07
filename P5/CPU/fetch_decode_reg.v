// F/D 流水寄存器：保存 co_current_pc、co_instruction_word、n9a45e36e。
// 优先级：同步 reset > n776476bb > n59d99b0b > 保持。
module co_fetch_decode_reg (
    input  wire        clk,
    input  wire        reset,
    input  wire        n776476bb,
    input  wire        n59d99b0b,
    input  wire [31:0] co_fetch_pc,
    input  wire [31:0] co_fetch_instruction,
    input  wire        n23235156,
    output reg  [31:0] pc_d,
    output reg  [31:0] n8a4863be,
    output reg         valid_d
);
    always @(posedge clk) begin
        if (reset || n776476bb) begin
            pc_d    <= 0;
            n8a4863be <= 0;
            valid_d <= 0;
        end else if (n59d99b0b) begin
            pc_d    <= co_fetch_pc;
            n8a4863be <= co_fetch_instruction;
            valid_d <= n23235156;
        end
    end
endmodule
