module n699534a6 (
    input  wire        clk,
    input  wire        reset,
    input  wire        nda53e9ed,
    input  wire        n56af16b8,
    input  wire [31:0] n41d600b0,
    input  wire [31:0] nf39ba98f,
    input  wire        n4a7c0772,
    input  wire [ 4:0] n2c3751b3,
    input  wire        nb49d8532,
    output reg  [31:0] pc_d,
    output reg  [31:0] n25d0323f,
    output reg         valid_d,
    output reg  [ 4:0] n732aacb2,
    output reg         nfd2914ce
);
    always @(posedge clk) begin
        if (reset || nda53e9ed) begin
            pc_d       <= 0;
            n25d0323f    <= 0;
            valid_d    <= 0;
            n732aacb2 <= 0;
            nfd2914ce       <= 0;
        end else if (n56af16b8) begin
            pc_d       <= n41d600b0;
            n25d0323f    <= nf39ba98f;
            valid_d    <= n4a7c0772;
            n732aacb2 <= n2c3751b3;
            nfd2914ce       <= nb49d8532;
        end
    end
endmodule
