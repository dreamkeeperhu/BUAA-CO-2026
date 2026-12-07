// D/E 流水寄存器：co_current_pc、co_instruction_word、n7fd971d6、两路操作数 n77f53680/n1adc5c79、第三读口 r3/n441ab9ba、条件 cond、备用值 n1b277e74 / tmp2。
// 优先级：同步 reset > n063a28f0（塞气泡）> n3d1f5ca3 > 保持。
// 加一根过级信号要改三处：端口表、always 两段、mips.v 例化。
module co_decode_execute_reg (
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
    input  wire [ 4:0] nd0102402,          // 第三读口的编号
    input  wire [31:0] n4dfcd6cd,         // 第三读口的值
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
