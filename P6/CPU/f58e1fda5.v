module n898cd0ec (
    input  wire        clk,
    input  wire        reset,
    input  wire        n063a28f0,
    input  wire        n3d1f5ca3,
    input  wire [31:0] pc_e,
    input  wire [31:0] nb0038f1b,
    input  wire        valid_e,
    input  wire [31:0] alu_out_e,
    input  wire [31:0] n5f770625,
    input  wire [31:0] nd5b96080,
    input  wire        n4c5aa80f,
    input  wire [31:0] n77c9edb5,
    input  wire [31:0] n3e2ab23d,
    input  wire [ 4:0] n95527b81,
    input  wire [31:0] n8496b42e,
    output reg  [31:0] pc_m,
    output reg  [31:0] nb2bd9d65,
    output reg         valid_m,
    output reg  [31:0] n5bfdac5d,
    output reg  [31:0] nc033afa0,
    output reg  [31:0] n6731fedc,
    output reg         nf278d21d,
    output reg  [ 4:0] n10efb849,
    output reg  [31:0] na37bc9a7,
    output reg  [31:0] n9ffdb950,
    output reg  [31:0] n4fe1c12d
);
    always @(posedge clk) begin
        if (reset || n063a28f0) begin
            pc_m      <= 0;
            nb2bd9d65   <= 0;
            valid_m   <= 0;
            n5bfdac5d <= 0;
            nc033afa0     <= 0;
            n6731fedc     <= 0;
            nf278d21d    <= 0;
            n9ffdb950     <= 0;
            n4fe1c12d    <= 0;
            n10efb849  <= 0;
            na37bc9a7 <= 0;
        end else if (n3d1f5ca3) begin
            pc_m      <= pc_e;
            nb2bd9d65   <= nb0038f1b;
            valid_m   <= valid_e;
            n5bfdac5d <= alu_out_e;
            nc033afa0     <= n5f770625;
            n6731fedc     <= nd5b96080;
            nf278d21d    <= n4c5aa80f;
            n9ffdb950     <= n77c9edb5;
            n4fe1c12d    <= n3e2ab23d;
            n10efb849  <= n95527b81;
            na37bc9a7 <= n8496b42e;
        end
    end
endmodule
