// M/W 流水寄存器：co_current_pc、co_instruction_word、n5bfff5ec、n87ae0e8b、n3a65072b、两路操作数 n3fe2aa28/n91915401、第三读口 r3/na1286bd3、条件 cond、备用值 nda7325f4 / tmp2。
// 优先级：同步 reset > nda53e9ed > n56af16b8 > 保持。
module co_memory_writeback_reg (
    input  wire        clk,
    input  wire        reset,
    input  wire        nda53e9ed,
    input  wire        n56af16b8,
    input  wire [31:0] pc_m,
    input  wire [31:0] n6167a0d6,
    input  wire        valid_m,
    input  wire [31:0] n121d968c,
    input  wire [31:0] ne4fe0bc8,
    input  wire [31:0] n916d5fa2,
    input  wire [31:0] n0802aaff,
    input  wire        nc3d59822,
    input  wire [31:0] nad61e8a7,
    input  wire [31:0] n4a0289d0,
    input  wire [ 4:0] n9499db09,          // 第三读口的编号
    input  wire [31:0] n38c3c28b,         // 第三读口的值
    output reg  [31:0] pc_w,
    output reg  [31:0] n06d454fa,
    output reg         valid_w,
    output reg  [31:0] n5ff573ad,
    output reg  [31:0] ne3782c6c,
    output reg  [31:0] n7d210ed8,
    output reg  [31:0] n00cd9cf1,
    output reg         n11981a78,
    output reg  [ 4:0] n589907bb,
    output reg  [31:0] n69cb209f,
    output reg  [31:0] n697a1c41,
    output reg  [31:0] n4062bbd5
);
    always @(posedge clk) begin
        if (reset || nda53e9ed) begin
            pc_w       <= 0;
            n06d454fa    <= 0;
            valid_w    <= 0;
            n5ff573ad  <= 0;
            ne3782c6c <= 0;
            n7d210ed8      <= 0;
            n00cd9cf1      <= 0;
            n11981a78     <= 0;
            n697a1c41      <= 0;
            n4062bbd5     <= 0;
            n589907bb  <= 0;
            n69cb209f <= 0;
        end else if (n56af16b8) begin
            pc_w       <= pc_m;
            n06d454fa    <= n6167a0d6;
            valid_w    <= valid_m;
            n5ff573ad  <= n121d968c;
            ne3782c6c <= ne4fe0bc8;
            n7d210ed8      <= n916d5fa2;
            n00cd9cf1      <= n0802aaff;
            n11981a78     <= nc3d59822;
            n697a1c41      <= nad61e8a7;
            n4062bbd5     <= n4a0289d0;
            n589907bb  <= n9499db09;
            n69cb209f <= n38c3c28b;
        end
    end
endmodule
