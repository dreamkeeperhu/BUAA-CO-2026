// F 级：PC + IM；下一地址 co_next_pc 由顶层给出。
module co_fetch_stage (
    input  wire        clk,
    input  wire        reset,
    input  wire        n56af16b8,
    input  wire [31:0] co_next_pc,
    output wire [31:0] co_fetch_pc
);
    co_current_pc ncc338b69 (
        .clk (clk),
        .reset (reset),
        .n56af16b8 (n56af16b8),
        .co_next_pc (co_next_pc),
        .co_current_pc (co_fetch_pc)
    );
endmodule
