// ALU：纯组合，n9f5e0262 选运算功能（见 instruction_encodings.v 的 ALU_*）。n8d136a39 = nf753be3e 的值，nbab5f49f = nf9360140 的值或扩展后的立即数。
// 加运算：instruction_encodings.v 加 ALU_XXX，这里加一个 case。需要循环的（数 1 的个数、按位翻转…）用 for：
//     `ALU_XXX: begin
//         n9eb6cc3b = 0;
//         for (n14867eb4 = 0; n14867eb4 < 32; n14867eb4 = n14867eb4 + 1) n9eb6cc3b = n9eb6cc3b + n8d136a39[n14867eb4];
//         n85af495b = n9eb6cc3b;
//     end
// 有符号比较写 $signed(n8d136a39) < $signed(nbab5f49f)。
`include "instruction_encodings.v"
module co_integer_alu (
    input  wire [31:0] n8d136a39,
    input  wire [31:0] nbab5f49f,
    input  wire [ 3:0] n9f5e0262,
    output reg  [31:0] n85af495b
);
    integer n14867eb4;     // for 循环用
    integer n9eb6cc3b;   // 计数用

    always @(*) begin
        case (n9f5e0262)
            `n562119fc: n85af495b = n8d136a39 + nbab5f49f;
            `n017797cb: n85af495b = n8d136a39 - nbab5f49f;
            `n08b2e104:  n85af495b = n8d136a39 | nbab5f49f;
            `n3471b6c0: n85af495b = nbab5f49f << 16;
            `nf6aab96b: n85af495b = n8d136a39 & nbab5f49f;
            `n1f1ecd18: n85af495b = ($signed(n8d136a39) < $signed(nbab5f49f)) ? 1 : 0;
            `nede42e00: n85af495b = (n8d136a39 < nbab5f49f) ? 1 : 0;
            default:  n85af495b = 32'h0;
        endcase
    end
endmodule
