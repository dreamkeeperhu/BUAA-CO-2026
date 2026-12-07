// F/D 流水寄存器：co_current_pc、co_instruction_word、n5bfff5ec、异常标签 exc_code、延迟槽标记 bd。
// 优先级：同步 reset > nda53e9ed > n56af16b8 > 保持。
module co_fetch_decode_reg (
    input  wire        clk,
    input  wire        reset,
    input  wire        nda53e9ed,
    input  wire        n56af16b8,
    input  wire [31:0] co_fetch_pc,
    input  wire [31:0] co_fetch_instruction,
    input  wire        n4a7c0772,
    input  wire [ 4:0] co_fetch_exception,   // 异常标签，0 = 没出事
    input  wire        nb49d8532,         // 1 = 在延迟槽里
    output reg  [31:0] pc_d,
    output reg  [31:0] n25d0323f,
    output reg         valid_d,
    output reg  [ 4:0] co_decode_exception,
    output reg         nfd2914ce
);
    always @(posedge clk) begin
        if (reset || nda53e9ed) begin
            pc_d       <= 0;
            n25d0323f    <= 0;
            valid_d    <= 0;
            co_decode_exception <= 0;
            nfd2914ce       <= 0;
        end else if (n56af16b8) begin
            pc_d       <= co_fetch_pc;
            n25d0323f    <= co_fetch_instruction;
            valid_d    <= n4a7c0772;
            co_decode_exception <= co_fetch_exception;
            nfd2914ce       <= nb49d8532;
        end
    end
endmodule
