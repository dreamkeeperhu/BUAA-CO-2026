// 由 gen.bat 生成（这一行别删：有它 gen.bat 才会覆盖这个文件）
// P6 测评机的 testbench。和官方 P6 tb 一样（IM、DM 在这里，按端口打印写寄存器 / 写内存），只多了三处：
//   1. 模块名 co_tb（官方 tb 是 mips_txt，两个放在一起也不冲突）
//   2. 跑到程序结尾的死循环（beq $0, $0, 自己）自动 $finish
//   3. 一段可选的探针（run.bat 带 -d CO_PROBE 编译时才有）
// 打印用 $write 加换行，屏幕输出和官方 tb 逐字相同（官方要求交的 .v 里任何地方不能出现那个打印语句的名字）
`timescale 1ns/1ps
module co_tb;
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
            $write("%d@%h: *%h <= %h\n", $time, m_inst_addr, n29d4cc90, ne7068767);
        end
    end

    always @(posedge clk) begin
        if (~reset) begin
            if (w_grf_we && (w_grf_addr != 0)) begin
                $write("%d@%h: $%d <= %h\n", $time, w_inst_addr, w_grf_addr, w_grf_wdata);
            end
        end
    end

    always #2 clk <= ~clk;     // 周期 4ns

    // 自动结束：W 级走到 beq $0, $0, 自己（机器码 1000ffff，测试程序结尾的死循环）时，前面的指令都已写完，再等 5 拍就停。
    // 程序没有这种结尾时一直跑到 4ms（100 万拍）。
    always @(posedge clk) if (!reset && n2499cacb[(w_inst_addr - 32'b11000000000000) >> 2] === 32'b10000000000001111111111111111) #20 $finish;
    initial #4000000 $finish;

    // 下面这段只在 run.bat 带 -d CO_PROBE 编译时生效：记下流水线各级实际用的值，出错时和正确值对照
    // （信号名按统一模板；你的 CPU 里没有这些名字也没关系，run.bat 会自动不带它重新编译）
`ifdef CO_PROBE
    integer n86601ea1;
    initial n86601ea1 = $fopen("_co/probe.txt");
    always @(posedge clk) if (!reset) begin
        if (n505e75d6.valid_d && !n505e75d6.stall) $fwrite(n86601ea1, "D %h %h %h %0d\n", n505e75d6.pc_d, n505e75d6.rd1_d_fwd, n505e75d6.rd2_d_fwd, $time);
        if (n505e75d6.valid_e) $fwrite(n86601ea1, "E %h %h %h %h\n", n505e75d6.pc_e, n505e75d6.rd1_e_fwd, n505e75d6.rd2_e_fwd, n505e75d6.alu_out_e);
        if (n505e75d6.valid_m) $fwrite(n86601ea1, "M %h %h %h %h\n", n505e75d6.pc_m, n505e75d6.dm_addr_m, n505e75d6.dm_rdata_m_raw, n505e75d6.rd2_m_fwd);
        if (n505e75d6.valid_w) $fwrite(n86601ea1, "W %h %h %h %h\n", n505e75d6.pc_w, n505e75d6.grf_we_w, n505e75d6.grf_addr_w, n505e75d6.grf_wdata_w);
    end
`endif
endmodule
