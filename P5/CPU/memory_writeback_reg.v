// M/W 流水寄存器：co_current_pc、co_instruction_word、n9a45e36e、n407c7bb7、n71cff8c7、两路操作数 n93752459/n4ba2eb73、第三读口 r3/nc4e94fa6、条件 cond、备用值 n6271c382。
// 优先级：同步 reset > n776476bb > n59d99b0b > 保持。
module co_memory_writeback_reg (
    input  wire        clk,
    input  wire        reset,
    input  wire        n776476bb,
    input  wire        n59d99b0b,
    input  wire [31:0] pc_m,
    input  wire [31:0] n0073e79b,
    input  wire        valid_m,
    input  wire [31:0] n10c52b2b,
    input  wire [31:0] n707eb350,
    input  wire [31:0] n923ff1a9,
    input  wire [31:0] nfb00e780,
    input  wire        n70d40863,
    input  wire [31:0] nd64cf243,
    input  wire [ 4:0] nce8f1cb8,          // 第三读口的编号
    input  wire [31:0] n0244d960,         // 第三读口的值
    output reg  [31:0] pc_w,
    output reg  [31:0] n728ace03,
    output reg         valid_w,
    output reg  [31:0] nd49eefc5,
    output reg  [31:0] na18fb598,
    output reg  [31:0] n65d6c899,
    output reg  [31:0] n87c2a56a,
    output reg         nd3487604,
    output reg  [ 4:0] na4759719,
    output reg  [31:0] nb9b0366a,
    output reg  [31:0] nf43b1d18
);
    always @(posedge clk) begin
        if (reset || n776476bb) begin
            pc_w       <= 0;
            n728ace03    <= 0;
            valid_w    <= 0;
            nd49eefc5  <= 0;
            na18fb598 <= 0;
            n65d6c899      <= 0;
            n87c2a56a      <= 0;
            nd3487604     <= 0;
            nf43b1d18      <= 0;
            na4759719  <= 0;
            nb9b0366a <= 0;
        end else if (n59d99b0b) begin
            pc_w       <= pc_m;
            n728ace03    <= n0073e79b;
            valid_w    <= valid_m;
            nd49eefc5  <= n10c52b2b;
            na18fb598 <= n707eb350;
            n65d6c899      <= n923ff1a9;
            n87c2a56a      <= nfb00e780;
            nd3487604     <= n70d40863;
            nf43b1d18      <= nd64cf243;
            na4759719  <= nce8f1cb8;
            nb9b0366a <= n0244d960;
        end
    end
endmodule
