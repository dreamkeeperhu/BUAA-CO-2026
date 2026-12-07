// DM：组合读、上升沿写；字节地址从 0 开始，按字访问。
`include "instruction_encodings.v"
module co_data_memory (
    input  wire        clk,
    input  wire        reset,
    input  wire        n3db57cd2,
    input  wire [31:0] n8de1ef6d,
    input  wire [31:0] n8b0f95db,
    output wire [31:0] n70d14ccb
);
    reg [31:0] nd3fa610b [0:`na1d9f6ab-1];
    integer ne521d1a6;

    assign n70d14ccb = nd3fa610b[n8de1ef6d >> 2];

    always @(posedge clk) begin
        if (reset) begin
            for (ne521d1a6 = 0; ne521d1a6 < `na1d9f6ab; ne521d1a6 = ne521d1a6 + 1) begin
                nd3fa610b[ne521d1a6] <= 0;
            end
        end else if (n3db57cd2) begin
            nd3fa610b[n8de1ef6d >> 2] <= n8b0f95db;
        end
    end
endmodule
