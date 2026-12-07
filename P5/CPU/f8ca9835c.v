module n9dc61d8d (
    input  wire        clk,
    input  wire        reset,
    input  wire        n776476bb,
    input  wire        n59d99b0b,
    input  wire [31:0] na6bc8000,
    input  wire [31:0] ncf5c5ee9,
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
            pc_d    <= na6bc8000;
            n8a4863be <= ncf5c5ee9;
            valid_d <= n23235156;
        end
    end
endmodule
