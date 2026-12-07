// M/W 流水寄存器：co_current_pc、co_instruction_word、n7fd971d6、n755106ad、n6baaed05、两路操作数 n77f53680/n1adc5c79、第三读口 r3/n441ab9ba、条件 cond、备用值 n1b277e74 / tmp2。
// 优先级：同步 reset > n063a28f0 > n3d1f5ca3 > 保持。
module co_memory_writeback_reg (
    input  wire        clk,
    input  wire        reset,
    input  wire        n063a28f0,
    input  wire        n3d1f5ca3,
    input  wire [31:0] pc_m,
    input  wire [31:0] nb2bd9d65,
    input  wire        valid_m,
    input  wire [31:0] n5bfdac5d,
    input  wire [31:0] n1fcb7338,
    input  wire [31:0] nc033afa0,
    input  wire [31:0] n6731fedc,
    input  wire        nf278d21d,
    input  wire [31:0] n9ffdb950,
    input  wire [31:0] n4fe1c12d,
    input  wire [ 4:0] n10efb849,          // 第三读口的编号
    input  wire [31:0] na37bc9a7,         // 第三读口的值
    output reg  [31:0] pc_w,
    output reg  [31:0] ne6c0d8e1,
    output reg         valid_w,
    output reg  [31:0] nb1512d90,
    output reg  [31:0] nf79cd7af,
    output reg  [31:0] nc73facde,
    output reg  [31:0] n21ecf4bc,
    output reg         na2520088,
    output reg  [ 4:0] ne6a12d69,
    output reg  [31:0] nd363f066,
    output reg  [31:0] n68392aff,
    output reg  [31:0] n4ad4bf93
);
    always @(posedge clk) begin
        if (reset || n063a28f0) begin
            pc_w       <= 0;
            ne6c0d8e1    <= 0;
            valid_w    <= 0;
            nb1512d90  <= 0;
            nf79cd7af <= 0;
            nc73facde      <= 0;
            n21ecf4bc      <= 0;
            na2520088     <= 0;
            n68392aff      <= 0;
            n4ad4bf93     <= 0;
            ne6a12d69  <= 0;
            nd363f066 <= 0;
        end else if (n3d1f5ca3) begin
            pc_w       <= pc_m;
            ne6c0d8e1    <= nb2bd9d65;
            valid_w    <= valid_m;
            nb1512d90  <= n5bfdac5d;
            nf79cd7af <= n1fcb7338;
            nc73facde      <= nc033afa0;
            n21ecf4bc      <= n6731fedc;
            na2520088     <= nf278d21d;
            n68392aff      <= n9ffdb950;
            n4ad4bf93     <= n4fe1c12d;
            ne6a12d69  <= n10efb849;
            nd363f066 <= na37bc9a7;
        end
    end
endmodule
