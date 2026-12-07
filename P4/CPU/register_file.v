// GRF：32 个 32 位寄存器，两个组合读口，一个上升沿写口；$0 恒为 0。
module co_register_file (
    input  wire        clk,
    input  wire        reset,
    input  wire        n9a330529,
    input  wire [4:0]  n9cc7da88,
    input  wire [4:0]  n4a35d133,
    input  wire [4:0]  n010ef750,
    input  wire [31:0] nc49a71b8,
    output wire [31:0] n93de4582,
    output wire [31:0] nf9811c87
);
    reg [31:0] ndf517a2d [0:31];
    integer n963c02dc;

    assign n93de4582 = (n9cc7da88 == 0) ? 0 : ndf517a2d[n9cc7da88];
    assign nf9811c87 = (n4a35d133 == 0) ? 0 : ndf517a2d[n4a35d133];

    always @(posedge clk) begin
        if (reset) begin
            for (n963c02dc = 0; n963c02dc < 32; n963c02dc = n963c02dc + 1) begin
                ndf517a2d[n963c02dc] <= 0;
            end
        end else if (n9a330529) begin
            if (n010ef750 != 0) begin
                ndf517a2d[n010ef750] <= nc49a71b8;
            end
        end
    end
endmodule
