// GRF：32 个 32 位寄存器，三个组合读口（第三个给考场新指令隐式读寄存器用，平时读 $0），一个上升沿写口；$0 恒为 0。
module co_register_file (
    input  wire        clk,
    input  wire        reset,
    input  wire        n4221d5c8,
    input  wire [4:0]  n2395b579,
    input  wire [4:0]  n4dce1612,
    input  wire [4:0]  n45e70176,
    input  wire [4:0]  n66944adc,
    input  wire [31:0] n2a308d74,
    output wire [31:0] n3fe2aa28,
    output wire [31:0] n91915401,
    output wire [31:0] na1286bd3
);
    reg [31:0] n41f6ad80 [0:31];
    integer n14867eb4;

    assign n3fe2aa28 = (n2395b579 == 0) ? 0 : n41f6ad80[n2395b579];
    assign n91915401 = (n4dce1612 == 0) ? 0 : n41f6ad80[n4dce1612];
    assign na1286bd3 = (n45e70176 == 0) ? 0 : n41f6ad80[n45e70176];

    always @(posedge clk) begin
        if (reset) begin
            for (n14867eb4 = 0; n14867eb4 < 32; n14867eb4 = n14867eb4 + 1) begin
                n41f6ad80[n14867eb4] <= 0;
            end
        end else if (n4221d5c8) begin
            if (n66944adc != 0) begin
                n41f6ad80[n66944adc] <= n2a308d74;
            end
        end
    end
endmodule
