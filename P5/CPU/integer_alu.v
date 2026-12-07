// ALU：纯组合，naf955e53 选运算功能（见 instruction_encodings.v 的 ALU_*）。nb525722d = n50529732 的值，nac635424 = n170a4080 的值或扩展后的立即数。
// 加运算：instruction_encodings.v 加 ALU_XXX，这里加一个 case。需要循环的（数 1 的个数、按位翻转…）用 for：
//     `ALU_XXX: begin
//         nf4ee591c = 0;
//         for (ne521d1a6 = 0; ne521d1a6 < 32; ne521d1a6 = ne521d1a6 + 1) nf4ee591c = nf4ee591c + nb525722d[ne521d1a6];
//         n7f78e44b = nf4ee591c;
//     end
// 有符号比较写 $signed(nb525722d) < $signed(nac635424)。
`include "instruction_encodings.v"
module co_integer_alu (
    input  wire [31:0] nb525722d,
    input  wire [31:0] nac635424,
    input  wire [ 3:0] naf955e53,
    output reg  [31:0] n7f78e44b
);
    integer ne521d1a6;     // for 循环用
    integer nf4ee591c;   // 计数用

    always @(*) begin
        case (naf955e53)
            `n5a03c174: n7f78e44b = nb525722d + nac635424;
            `n7b833d28: n7f78e44b = nb525722d - nac635424;
            `nbd9cb09c:  n7f78e44b = nb525722d | nac635424;
            `n3442e0f3: n7f78e44b = nac635424 << 16;
            default:  n7f78e44b = 32'h0;
        endcase
    end
endmodule
