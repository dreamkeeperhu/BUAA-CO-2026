// P7 微系统顶层。流水线 CPU、地址桥和两个计时器在此连接。
// 地址桥把 M 级访问分发到数据存储器、计时器或中断发生器，并选择读回结果。
// CP0 接收的三路中断信号分别来自外部中断、Timer1 和 Timer0。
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
    wire [31:0] co_bus_address;
    wire [31:0] co_bus_write_data;
    wire [ 3:0] co_bus_write_mask;
    wire [31:0] co_bus_read_data;
    wire [ 5:0] co_interrupt_lines;
    wire        n5ac66f12;
    wire        n04cbb38b;
    wire [31:0] n85a94f9f;
    wire [31:0] n46844207;
    wire        n318a79d7;
    wire        nc04cd75d;

    co_pipeline_core neeb4c345 (
        .clk (clk),
        .reset (reset),
        .i_inst_addr (i_inst_addr),
        .i_inst_rdata (i_inst_rdata),
        .m_data_addr (co_bus_address),
        .m_data_rdata (co_bus_read_data),
        .m_data_wdata (co_bus_write_data),
        .m_data_byteen (co_bus_write_mask),
        .m_inst_addr (m_inst_addr),
        .w_grf_we (w_grf_we),
        .w_grf_addr (w_grf_addr),
        .w_grf_wdata (w_grf_wdata),
        .w_inst_addr (w_inst_addr),
        .macroscopic_pc (macroscopic_pc),
        .co_interrupt_lines (co_interrupt_lines)
    );

    co_address_bridge n8a480022 (
        .co_bus_address (co_bus_address),
        .co_bus_write_data (co_bus_write_data),
        .co_bus_write_mask (co_bus_write_mask),
        .co_bus_read_data (co_bus_read_data),
        .n3a65072b (m_data_rdata),
        .n7e2cdaf7 (m_data_byteen),
        .n85a94f9f (n85a94f9f),
        .n5ac66f12 (n5ac66f12),
        .n46844207 (n46844207),
        .n04cbb38b (n04cbb38b),
        .n0627e779 (m_int_byteen)
    );

    co_hardware_timer n156640d7 (
        .clk (clk),
        .reset (reset),
        .n6b7a2599 (co_bus_address[31:2]),
        .n68968a87 (n5ac66f12),
        .nfb3d8523 (co_bus_write_data),
        .n8b03b078 (n85a94f9f),
        .n6bedfe5e (n318a79d7)
    );

    co_hardware_timer n41492b39 (
        .clk (clk),
        .reset (reset),
        .n6b7a2599 (co_bus_address[31:2]),
        .n68968a87 (n04cbb38b),
        .nfb3d8523 (co_bus_write_data),
        .n8b03b078 (n46844207),
        .n6bedfe5e (nc04cd75d)
    );

    // 地址、写数据 DM 和中断发生器共用；写不写看 co_address_bridge 给的 ne6edb3e7
    assign m_data_addr  = co_bus_address;
    assign m_data_wdata = co_bus_write_data;
    assign m_int_addr   = co_bus_address;
    assign co_interrupt_lines        = {3'h0, interrupt, nc04cd75d, n318a79d7};
endmodule
`default_nettype wire
