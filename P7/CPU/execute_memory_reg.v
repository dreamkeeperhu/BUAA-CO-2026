// E/M 流水寄存器：co_current_pc、co_instruction_word、n5bfff5ec、n87ae0e8b、两路操作数 n3fe2aa28/n91915401、第三读口 r3/na1286bd3、条件 cond、备用值 nda7325f4 / tmp2、异常标签 exc_code、延迟槽标记 bd。
// 优先级：同步 reset > nda53e9ed > n56af16b8 > 保持。
module co_execute_memory_reg (
    input  wire        clk,
    input  wire        reset,
    input  wire        nda53e9ed,
    input  wire        n56af16b8,
    input  wire [31:0] pc_e,
    input  wire [31:0] n6abf30d2,
    input  wire        valid_e,
    input  wire [31:0] alu_out_e,
    input  wire [31:0] n3c627373,
    input  wire [31:0] nd8f32d0b,
    input  wire        ndd9fd3a9,
    input  wire [31:0] na06ee127,
    input  wire [31:0] n7f6fad6f,
    input  wire [ 4:0] n8ba0a2ed,          // 第三读口的编号
    input  wire [31:0] na4a7b7b5,         // 第三读口的值
    input  wire [ 4:0] co_execute_exception,   // 异常标签，0 = 没出事
    input  wire        n9703c8b1,         // 1 = 在延迟槽里
    output reg  [31:0] pc_m,
    output reg  [31:0] n6167a0d6,
    output reg         valid_m,
    output reg  [31:0] n121d968c,
    output reg  [31:0] n916d5fa2,
    output reg  [31:0] n0802aaff,
    output reg         nc3d59822,
    output reg  [ 4:0] n9499db09,
    output reg  [31:0] n38c3c28b,
    output reg  [31:0] nad61e8a7,
    output reg  [31:0] n4a0289d0,
    output reg  [ 4:0] co_memory_exception,
    output reg         nf923c223
);
    always @(posedge clk) begin
        if (reset || nda53e9ed) begin
            pc_m       <= 0;
            n6167a0d6    <= 0;
            valid_m    <= 0;
            n121d968c  <= 0;
            n916d5fa2      <= 0;
            n0802aaff      <= 0;
            nc3d59822     <= 0;
            nad61e8a7      <= 0;
            n4a0289d0     <= 0;
            n9499db09  <= 0;
            n38c3c28b <= 0;
            co_memory_exception <= 0;
            nf923c223       <= 0;
        end else if (n56af16b8) begin
            pc_m       <= pc_e;
            n6167a0d6    <= n6abf30d2;
            valid_m    <= valid_e;
            n121d968c  <= alu_out_e;
            n916d5fa2      <= n3c627373;
            n0802aaff      <= nd8f32d0b;
            nc3d59822     <= ndd9fd3a9;
            nad61e8a7      <= na06ee127;
            n4a0289d0     <= n7f6fad6f;
            n9499db09  <= n8ba0a2ed;
            n38c3c28b <= na4a7b7b5;
            co_memory_exception <= co_execute_exception;
            nf923c223       <= n9703c8b1;
        end
    end
endmodule
