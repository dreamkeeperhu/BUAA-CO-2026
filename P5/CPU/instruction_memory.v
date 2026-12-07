// IM：按字节地址组合读出一条指令；从 code.txt 初始化，不接时钟。
`include "instruction_encodings.v"
module co_instruction_memory (
    input  wire [31:0] n8de1ef6d,
    output wire [31:0] co_instruction_word
);
    reg [31:0] nd3fa610b [0:`n7953794f-1];

    initial begin
        $readmemh("code.txt", nd3fa610b);
    end

    assign co_instruction_word = nd3fa610b[(n8de1ef6d - `n28d0d52a) >> 2];
endmodule
