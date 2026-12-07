// M 级访存：DM 组合读、上升沿写，按字访问。控制和数据全由顶层给，本模块不译码。
`include "instruction_encodings.v"
module co_memory_access_stage (
    input  wire        clk,
    input  wire        reset,
    input  wire [31:0] n8de1ef6d,
    input  wire        n3db57cd2,
    input  wire [31:0] nfe5c5307,
    output wire [31:0] n4bdccf6d
);
    co_data_memory nc262ac57 (
        .clk (clk),
        .reset (reset),
        .n3db57cd2 (n3db57cd2),
        .n8de1ef6d (n8de1ef6d),
        .n8b0f95db (nfe5c5307),
        .n70d14ccb (n4bdccf6d)
    );
endmodule
