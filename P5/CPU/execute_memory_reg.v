// E/M 流水寄存器：co_current_pc、co_instruction_word、n9a45e36e、n407c7bb7、两路操作数 n93752459/n4ba2eb73、第三读口 r3/nc4e94fa6、条件 cond、备用值 n6271c382。
// 优先级：同步 reset > n776476bb > n59d99b0b > 保持。
module co_execute_memory_reg (
    input  wire        clk,
    input  wire        reset,
    input  wire        n776476bb,
    input  wire        n59d99b0b,
    input  wire [31:0] pc_e,
    input  wire [31:0] n04c44f49,
    input  wire        valid_e,
    input  wire [31:0] alu_out_e,
    input  wire [31:0] nc6a8b675,
    input  wire [31:0] n6770e0d4,
    input  wire        nf94416b5,
    input  wire [31:0] nd73c0b16,
    input  wire [ 4:0] n955a2fdb,          // 第三读口的编号
    input  wire [31:0] n1427c405,         // 第三读口的值
    output reg  [31:0] pc_m,
    output reg  [31:0] n0073e79b,
    output reg         valid_m,
    output reg  [31:0] n10c52b2b,
    output reg  [31:0] n923ff1a9,
    output reg  [31:0] nfb00e780,
    output reg         n70d40863,
    output reg  [ 4:0] nce8f1cb8,
    output reg  [31:0] n0244d960,
    output reg  [31:0] nd64cf243
);
    always @(posedge clk) begin
        if (reset || n776476bb) begin
            pc_m      <= 0;
            n0073e79b   <= 0;
            valid_m   <= 0;
            n10c52b2b <= 0;
            n923ff1a9     <= 0;
            nfb00e780     <= 0;
            n70d40863    <= 0;
            nd64cf243     <= 0;
            nce8f1cb8  <= 0;
            n0244d960 <= 0;
        end else if (n59d99b0b) begin
            pc_m      <= pc_e;
            n0073e79b   <= n04c44f49;
            valid_m   <= valid_e;
            n10c52b2b <= alu_out_e;
            n923ff1a9     <= nc6a8b675;
            nfb00e780     <= n6770e0d4;
            n70d40863    <= nf94416b5;
            nd64cf243     <= nd73c0b16;
            nce8f1cb8  <= n955a2fdb;
            n0244d960 <= n1427c405;
        end
    end
endmodule
