// IM：按字节地址组合读出一条指令；从 code.txt 初始化，不接时钟。
`include "instruction_encodings.v"
module co_instruction_memory (
    input  wire [31:0] nd85b7c2f,
    output wire [31:0] co_instruction_word
);
    reg [31:0] n9b9535dd [0:`n4211f2d4-1];

    initial begin
        $readmemh("code.txt", n9b9535dd);
    end

    assign co_instruction_word = n9b9535dd[(nd85b7c2f - `n287c8b07) >> 2];
endmodule
