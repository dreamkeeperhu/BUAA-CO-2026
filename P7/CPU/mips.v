`default_nettype none
module mips (
    input  wire        clk,
    input  wire        reset,
    input  wire        interrupt,
    output wire [31:0] macroscopic_pc,
    output wire [31:0] i_inst_addr,
    input  wire [31:0] i_inst_rdata,
    output wire [31:0] m_data_addr,
    input  wire [31:0] m_data_rdata,
    output wire [31:0] m_data_wdata,
    output wire [ 3:0] m_data_byteen,
    output wire [31:0] m_int_addr,
    output wire [ 3:0] m_int_byteen,
    output wire [31:0] m_inst_addr,
    output wire        w_grf_we,
    output wire [ 4:0] w_grf_addr,
    output wire [31:0] w_grf_wdata,
    output wire [31:0] w_inst_addr
);
    wire [31:0] n7b07a754;
    wire [31:0] nc2776267;
    wire [ 3:0] need66f18;
    wire [31:0] n3b75bd0b;
    wire [ 5:0] nff22a2cf;
    wire        n5ac66f12;
    wire        n04cbb38b;
    wire [31:0] n85a94f9f;
    wire [31:0] n46844207;
    wire        n318a79d7;
    wire        nc04cd75d;

    nc635b1f5 neeb4c345 (
        .clk           (clk),
        .reset         (reset),
        .i_inst_addr   (i_inst_addr),
        .i_inst_rdata  (i_inst_rdata),
        .m_data_addr   (n7b07a754),
        .m_data_rdata  (n3b75bd0b),
        .m_data_wdata  (nc2776267),
        .m_data_byteen (need66f18),
        .m_inst_addr   (m_inst_addr),
        .w_grf_we      (w_grf_we),
        .w_grf_addr    (w_grf_addr),
        .w_grf_wdata   (w_grf_wdata),
        .w_inst_addr   (w_inst_addr),
        .macroscopic_pc(macroscopic_pc),
        .nff22a2cf         (nff22a2cf)
    );

    n37d46951 n8a480022 (
        .n7b07a754  (n7b07a754),
        .nc2776267 (nc2776267),
        .need66f18(need66f18),
        .n3b75bd0b (n3b75bd0b),
        .n3a65072b  (m_data_rdata),
        .n7e2cdaf7 (m_data_byteen),
        .n85a94f9f (n85a94f9f),
        .n5ac66f12    (n5ac66f12),
        .n46844207 (n46844207),
        .n04cbb38b    (n04cbb38b),
        .n0627e779(m_int_byteen)
    );

    n16dcb6cb n156640d7 (
        .clk  (clk),
        .reset(reset),
        .n6b7a2599 (n7b07a754[31:2]),
        .n68968a87   (n5ac66f12),
        .nfb3d8523  (nc2776267),
        .n8b03b078 (n85a94f9f),
        .n6bedfe5e  (n318a79d7)
    );

    n16dcb6cb n41492b39 (
        .clk  (clk),
        .reset(reset),
        .n6b7a2599 (n7b07a754[31:2]),
        .n68968a87   (n04cbb38b),
        .nfb3d8523  (nc2776267),
        .n8b03b078 (n46844207),
        .n6bedfe5e  (nc04cd75d)
    );

    assign m_data_addr  = n7b07a754;
    assign m_data_wdata = nc2776267;
    assign m_int_addr   = n7b07a754;
    assign nff22a2cf        = {3'h0, interrupt, nc04cd75d, n318a79d7};
endmodule
`default_nettype wire
