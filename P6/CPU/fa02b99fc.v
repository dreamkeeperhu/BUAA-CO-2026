module n7d367675 (
    input  wire        clk,
    input  wire        reset,
    input  wire        n063a28f0,
    input  wire        n3d1f5ca3,
    input  wire [31:0] pc_d,
    input  wire [31:0] n14ea1ec9,
    input  wire        valid_d,
    input  wire [31:0] n6067e5ec,
    input  wire [31:0] n344d8323,
    input  wire        ncac0edfd,
    input  wire [31:0] nc499772c,
    input  wire [31:0] n62bf9731,
    input  wire [ 4:0] nd0102402,
    input  wire [31:0] n4dfcd6cd,
    output reg  [31:0] pc_e,
    output reg  [31:0] nb0038f1b,
    output reg         valid_e,
    output reg  [31:0] n5f770625,
    output reg  [31:0] nd5b96080,
    output reg         n4c5aa80f,
    output reg  [ 4:0] n95527b81,
    output reg  [31:0] n8496b42e,
    output reg  [31:0] n77c9edb5,
    output reg  [31:0] n3e2ab23d
);
    always @(posedge clk) begin
        if (reset || n063a28f0) begin
            pc_e    <= 0;
            nb0038f1b <= 0;
            valid_e <= 0;
            n5f770625   <= 0;
            nd5b96080   <= 0;
            n4c5aa80f  <= 0;
            n77c9edb5   <= 0;
            n3e2ab23d  <= 0;
            n95527b81  <= 0;
            n8496b42e <= 0;
        end else if (n3d1f5ca3) begin
            pc_e    <= pc_d;
            nb0038f1b <= n14ea1ec9;
            valid_e <= valid_d;
            n5f770625   <= n6067e5ec;
            nd5b96080   <= n344d8323;
            n4c5aa80f  <= ncac0edfd;
            n77c9edb5   <= nc499772c;
            n3e2ab23d  <= n62bf9731;
            n95527b81  <= nd0102402;
            n8496b42e <= n4dfcd6cd;
        end
    end
endmodule
