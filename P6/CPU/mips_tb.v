`timescale 1ns/1ps

module mips_txt;

    reg clk;
    reg reset;

    wire [31:0] i_inst_addr;
    wire [31:0] i_inst_rdata;

    wire [31:0] m_data_addr;
    wire [31:0] m_data_rdata;
    wire [31:0] m_data_wdata;
    wire [3 :0] m_data_byteen;

    wire [31:0] m_inst_addr;

    wire w_grf_we;
    wire [4:0] w_grf_addr;
    wire [31:0] w_grf_wdata;

    wire [31:0] w_inst_addr;

    mips n505e75d6(
        .clk (clk),
        .reset (reset),

        .i_inst_addr (i_inst_addr),
        .i_inst_rdata (i_inst_rdata),

        .m_data_addr (m_data_addr),
        .m_data_rdata (m_data_rdata),
        .m_data_wdata (m_data_wdata),
        .m_data_byteen (m_data_byteen),

        .m_inst_addr (m_inst_addr),

        .w_grf_we (w_grf_we),
        .w_grf_addr (w_grf_addr),
        .w_grf_wdata (w_grf_wdata),

        .w_inst_addr (w_inst_addr)
    );

    integer n98ac43b8;
    reg [31:0] n29d4cc90;
    reg [31:0] ne7068767;
    reg [31:0] na3dc3f99[0:4095];
    reg [31:0] n2499cacb[0:4095];

    assign m_data_rdata = na3dc3f99[m_data_addr >> 2];
    assign i_inst_rdata = n2499cacb[(i_inst_addr - 32'b11000000000000) >> 2];

    initial begin
        $readmemh("code.txt", n2499cacb);
        for (n98ac43b8 = 0; n98ac43b8 < 4096; n98ac43b8 = n98ac43b8 + 1) na3dc3f99[n98ac43b8] <= 0;
    end

    initial begin
        clk = 0;
        reset = 1;
        #20 reset = 0;
    end

    always @(*) begin
        ne7068767 = na3dc3f99[m_data_addr >> 2];
        n29d4cc90 = m_data_addr & 32'b11111111111111111111111111111100;
        if (m_data_byteen[3]) ne7068767[31:24] = m_data_wdata[31:24];
        if (m_data_byteen[2]) ne7068767[23:16] = m_data_wdata[23:16];
        if (m_data_byteen[1]) ne7068767[15: 8] = m_data_wdata[15: 8];
        if (m_data_byteen[0]) ne7068767[7 : 0] = m_data_wdata[7 : 0];
    end

    always @(posedge clk) begin
        if (reset) for (n98ac43b8 = 0; n98ac43b8 < 4096; n98ac43b8 = n98ac43b8 + 1) na3dc3f99[n98ac43b8] <= 0;
        else if (|m_data_byteen) begin
            na3dc3f99[n29d4cc90 >> 2] <= ne7068767;
            $display("%d@%h: *%h <= %h", $time, m_inst_addr, n29d4cc90, ne7068767);
        end
    end

    always @(posedge clk) begin
        if (~reset) begin
            if (w_grf_we && (w_grf_addr != 0)) begin
                $display("%d@%h: $%d <= %h", $time, w_inst_addr, w_grf_addr, w_grf_wdata);
            end
        end
    end

    always #2 clk <= ~clk;

endmodule
