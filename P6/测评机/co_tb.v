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

    mips uut(
        .clk(clk),
        .reset(reset),

        .i_inst_addr(i_inst_addr),
        .i_inst_rdata(i_inst_rdata),

        .m_data_addr(m_data_addr),
        .m_data_rdata(m_data_rdata),
        .m_data_wdata(m_data_wdata),
        .m_data_byteen(m_data_byteen),

        .m_inst_addr(m_inst_addr),

        .w_grf_we(w_grf_we),
        .w_grf_addr(w_grf_addr),
        .w_grf_wdata(w_grf_wdata),

        .w_inst_addr(w_inst_addr)
    );

    integer i;
    reg [31:0] fixed_addr;
    reg [31:0] fixed_wdata;
    reg [31:0] data[0:4095];
    reg [31:0] inst[0:4095];

    assign m_data_rdata = data[m_data_addr >> 2];
    assign i_inst_rdata = inst[(i_inst_addr - 32'h3000) >> 2];

    initial begin
        $readmemh("code.txt", inst);
        for (i = 0; i < 4096; i = i + 1) data[i] <= 0;
    end

    initial begin
        clk = 0;
        reset = 1;
        #20 reset = 0;
    end

    always @(*) begin
        fixed_wdata = data[m_data_addr >> 2];
        fixed_addr = m_data_addr & 32'hfffffffc;
        if (m_data_byteen[3]) fixed_wdata[31:24] = m_data_wdata[31:24];
        if (m_data_byteen[2]) fixed_wdata[23:16] = m_data_wdata[23:16];
        if (m_data_byteen[1]) fixed_wdata[15: 8] = m_data_wdata[15: 8];
        if (m_data_byteen[0]) fixed_wdata[7 : 0] = m_data_wdata[7 : 0];
    end

    always @(posedge clk) begin
        if (reset) for (i = 0; i < 4096; i = i + 1) data[i] <= 0;
        else if (|m_data_byteen) begin
            data[fixed_addr >> 2] <= fixed_wdata;
            $write("%d@%h: *%h <= %h\n", $time, m_inst_addr, fixed_addr, fixed_wdata);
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
    always @(posedge clk) if (!reset && inst[(w_inst_addr - 32'h3000) >> 2] === 32'h1000ffff) #20 $finish;
    initial #4000000 $finish;

    // 下面这段只在 run.bat 带 -d CO_PROBE 编译时生效：记下流水线各级实际用的值，出错时和正确值对照 
    // （信号名按统一模板；你的 CPU 里没有这些名字也没关系，run.bat 会自动不带它重新编译） 
`ifdef CO_PROBE
    integer co_f;
    initial co_f = $fopen("_co/probe.txt");
    always @(posedge clk) if (!reset) begin
        if (uut.valid_d && !uut.stall) $fwrite(co_f, "D %h %h %h %0d\n", uut.pc_d, uut.rd1_d_fwd, uut.rd2_d_fwd, $time);
        if (uut.valid_e) $fwrite(co_f, "E %h %h %h %h\n", uut.pc_e, uut.rd1_e_fwd, uut.rd2_e_fwd, uut.alu_out_e);
        if (uut.valid_m) $fwrite(co_f, "M %h %h %h %h\n", uut.pc_m, uut.dm_addr_m, uut.dm_rdata_m_raw, uut.rd2_m_fwd);
        if (uut.valid_w) $fwrite(co_f, "W %h %h %h %h\n", uut.pc_w, uut.grf_we_w, uut.grf_addr_w, uut.grf_wdata_w);
    end
`endif
endmodule
