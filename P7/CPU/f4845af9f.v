`include "f78401b62.v"
module naea6f287 (
    input  wire        clk,
    input  wire        reset,
    input  wire [ 4:0] n84d712ed,
    input  wire [31:0] n58f835e1,
    input  wire [31:0] n47c5a6fb,
    input  wire [31:0] n94f2d89e,
    output wire [31:0] n7fddba30,
    output wire [31:0] n50a9ad71,
    output wire [31:0] ncbbedf86,
    output wire [31:0] nbc803478
);
    reg [31:0] n45a112a4;
    reg [31:0] n9980ae6e;
    reg [31:0] n08e46919;

    always @(posedge clk) begin
        if (reset) begin
            n45a112a4      <= 0;
            n9980ae6e   <= 0;
            n08e46919 <= 0;
        end else begin
            n45a112a4      <= n58f835e1;
            n9980ae6e   <= n47c5a6fb;
            n08e46919 <= n94f2d89e;
        end
    end

    assign n7fddba30 = (n84d712ed == 5'b1100) ? n45a112a4
                 : (n84d712ed == 5'b1101) ? n9980ae6e
                 : (n84d712ed == 5'b1110) ? n08e46919
                 :                   32'h0;
    assign nbc803478       = n08e46919;
    assign n50a9ad71    = n45a112a4;
    assign ncbbedf86 = n9980ae6e;
endmodule
