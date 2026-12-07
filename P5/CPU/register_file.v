// GRF：32 个 32 位寄存器，三个组合读口（第三个给考场新指令隐式读寄存器用，平时读 $0），一个上升沿写口；$0 恒为 0。
module co_register_file (
    input  wire        clk,
    input  wire        reset,
    input  wire        n3db57cd2,
    input  wire [4:0]  n3782fca9,
    input  wire [4:0]  na885fa5f,
    input  wire [4:0]  nf9e0e9e6,
    input  wire [4:0]  n2a7260c1,
    input  wire [31:0] n8b0f95db,
    output wire [31:0] n93752459,
    output wire [31:0] n4ba2eb73,
    output wire [31:0] nc4e94fa6
);
    reg [31:0] n73f3e0ce [0:31];
    integer ne521d1a6;

    assign n93752459 = (n3782fca9 == 0) ? 0 : n73f3e0ce[n3782fca9];
    assign n4ba2eb73 = (na885fa5f == 0) ? 0 : n73f3e0ce[na885fa5f];
    assign nc4e94fa6 = (nf9e0e9e6 == 0) ? 0 : n73f3e0ce[nf9e0e9e6];

    always @(posedge clk) begin
        if (reset) begin
            for (ne521d1a6 = 0; ne521d1a6 < 32; ne521d1a6 = ne521d1a6 + 1) begin
                n73f3e0ce[ne521d1a6] <= 0;
            end
        end else if (n3db57cd2) begin
            if (n2a7260c1 != 0) begin
                n73f3e0ce[n2a7260c1] <= n8b0f95db;
            end
        end
    end
endmodule
