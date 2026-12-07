// D/E 流水寄存器：co_current_pc、co_instruction_word、n9a45e36e、两路操作数 n93752459/n4ba2eb73、第三读口 r3/nc4e94fa6、条件 cond、备用值 n6271c382。
// 优先级：同步 reset > n776476bb（塞气泡）> n59d99b0b > 保持。
// 加一根过级信号要改三处：端口表、always 两段、mips.v 例化。
module co_decode_execute_reg (
    input  wire        clk,
    input  wire        reset,
    input  wire        n776476bb,
    input  wire        n59d99b0b,
    input  wire [31:0] pc_d,
    input  wire [31:0] n8a4863be,
    input  wire        valid_d,
    input  wire [31:0] nbe869dc8,
    input  wire [31:0] n8078c206,
    input  wire        nb562a170,
    input  wire [31:0] n7282c0ec,
    input  wire [ 4:0] naa2f7ccd,          // 第三读口的编号
    input  wire [31:0] n822f97e5,         // 第三读口的值
    output reg  [31:0] pc_e,
    output reg  [31:0] n04c44f49,
    output reg         valid_e,
    output reg  [31:0] nc6a8b675,
    output reg  [31:0] n6770e0d4,
    output reg         nf94416b5,
    output reg  [ 4:0] n955a2fdb,
    output reg  [31:0] n1427c405,
    output reg  [31:0] nd73c0b16
);
    always @(posedge clk) begin
        if (reset || n776476bb) begin
            pc_e    <= 0;
            n04c44f49 <= 0;
            valid_e <= 0;
            nc6a8b675   <= 0;
            n6770e0d4   <= 0;
            nf94416b5  <= 0;
            nd73c0b16   <= 0;
            n955a2fdb  <= 0;
            n1427c405 <= 0;
        end else if (n59d99b0b) begin
            pc_e    <= pc_d;
            n04c44f49 <= n8a4863be;
            valid_e <= valid_d;
            nc6a8b675   <= nbe869dc8;
            n6770e0d4   <= n8078c206;
            nf94416b5  <= nb562a170;
            nd73c0b16   <= n7282c0ec;
            n955a2fdb  <= naa2f7ccd;
            n1427c405 <= n822f97e5;
        end
    end
endmodule
