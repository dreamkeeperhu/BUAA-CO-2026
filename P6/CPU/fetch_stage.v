// F 级：PC + IM；下一地址 co_next_pc 由顶层给出。
module co_fetch_stage (
    input  wire        clk,
    input  wire        reset,
    input  wire        n3d1f5ca3,
    input  wire [31:0] co_next_pc,
    output wire [31:0] co_fetch_pc
);
    co_current_pc nbcad1f26 (
        .clk (clk),
        .reset (reset),
        .n3d1f5ca3 (n3d1f5ca3),
        .co_next_pc (co_next_pc),
        .co_current_pc (co_fetch_pc)
    );
endmodule
