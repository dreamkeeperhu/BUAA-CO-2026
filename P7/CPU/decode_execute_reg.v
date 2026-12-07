// D/E 流水寄存器：co_current_pc、co_instruction_word、n5bfff5ec、两路操作数 n3fe2aa28/n91915401、第三读口 r3/na1286bd3、条件 cond、备用值 nda7325f4 / tmp2、异常标签 exc_code、延迟槽标记 bd。
// 优先级：同步 reset > nda53e9ed（受理异常，全清）> nfdf6c0de（暂停塞气泡）> n56af16b8 > 保持。
// 暂停塞的气泡保留 D 级那条的 co_current_pc 和 bd：气泡流到 M 级时，宏观 PC 和 EPC 就是被卡住的那条。
// 加一根过级信号要改三处：端口表、always 三段、mips.v 例化。
module co_decode_execute_reg (
    input  wire        clk,
    input  wire        reset,
    input  wire        nda53e9ed,
    input  wire        nfdf6c0de,
    input  wire        n56af16b8,
    input  wire [31:0] pc_d,
    input  wire [31:0] n25d0323f,
    input  wire        valid_d,
    input  wire [31:0] n475b6c67,
    input  wire [31:0] n2d81a697,
    input  wire        n314fb874,
    input  wire [31:0] nc501f0a8,
    input  wire [31:0] n7b74ab94,
    input  wire [ 4:0] n5ab449db,          // 第三读口的编号
    input  wire [31:0] nf06234ec,         // 第三读口的值
    input  wire [ 4:0] co_decode_exception,   // 异常标签，0 = 没出事
    input  wire        nfd2914ce,         // 1 = 在延迟槽里
    output reg  [31:0] pc_e,
    output reg  [31:0] n6abf30d2,
    output reg         valid_e,
    output reg  [31:0] n3c627373,
    output reg  [31:0] nd8f32d0b,
    output reg         ndd9fd3a9,
    output reg  [ 4:0] n8ba0a2ed,
    output reg  [31:0] na4a7b7b5,
    output reg  [31:0] na06ee127,
    output reg  [31:0] n7f6fad6f,
    output reg  [ 4:0] co_execute_exception,
    output reg         n9703c8b1
);
    always @(posedge clk) begin
        if (reset || nda53e9ed) begin
            pc_e       <= 0;
            n6abf30d2    <= 0;
            valid_e    <= 0;
            n3c627373      <= 0;
            nd8f32d0b      <= 0;
            ndd9fd3a9     <= 0;
            na06ee127      <= 0;
            n7f6fad6f     <= 0;
            n8ba0a2ed  <= 0;
            na4a7b7b5 <= 0;
            co_execute_exception <= 0;
            n9703c8b1       <= 0;
        end else if (nfdf6c0de) begin
            pc_e       <= pc_d;     // 气泡带着被卡住那条的 co_current_pc、bd
            n6abf30d2    <= 0;
            valid_e    <= 0;
            n3c627373      <= 0;
            nd8f32d0b      <= 0;
            ndd9fd3a9     <= 0;
            na06ee127      <= 0;
            n7f6fad6f     <= 0;
            n8ba0a2ed  <= 0;
            na4a7b7b5 <= 0;
            co_execute_exception <= 0;
            n9703c8b1       <= nfd2914ce;
        end else if (n56af16b8) begin
            pc_e       <= pc_d;
            n6abf30d2    <= n25d0323f;
            valid_e    <= valid_d;
            n3c627373      <= n475b6c67;
            nd8f32d0b      <= n2d81a697;
            ndd9fd3a9     <= n314fb874;
            na06ee127      <= nc501f0a8;
            n7f6fad6f     <= n7b74ab94;
            n8ba0a2ed  <= n5ab449db;
            na4a7b7b5 <= nf06234ec;
            co_execute_exception <= co_decode_exception;
            n9703c8b1       <= nfd2914ce;
        end
    end
endmodule
