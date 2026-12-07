// F 级：PC + IM；下一地址 co_next_pc 由顶层给出。
module co_fetch_stage (
    input  wire        clk,
    input  wire        reset,
    input  wire        n59d99b0b,
    input  wire [31:0] co_next_pc,
    output wire [31:0] co_fetch_pc,
    output wire [31:0] co_fetch_instruction
);
    co_current_pc n1ac54977 (
        .clk (clk),
        .reset (reset),
        .n59d99b0b (n59d99b0b),
        .co_next_pc (co_next_pc),
        .co_current_pc (co_fetch_pc)
    );

    co_instruction_memory na52fb407 (
        .n8de1ef6d (co_fetch_pc),
        .co_instruction_word (co_fetch_instruction)
    );
endmodule
