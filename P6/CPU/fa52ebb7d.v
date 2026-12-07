module n499e0cae (
    input  wire        clk,
    input  wire        reset,
    input  wire        n063a28f0,
    input  wire        n3d1f5ca3,
    input  wire [31:0] nace81c66,
    input  wire [31:0] nadacb1c7,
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
            pc_d    <= nace81c66;
            n14ea1ec9 <= nadacb1c7;
            valid_d <= n671c90d0;
        end
    end
endmodule
