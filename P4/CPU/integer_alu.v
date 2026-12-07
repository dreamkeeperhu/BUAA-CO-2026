// ALU：纯组合，n9b171e93 选运算功能（见 instruction_encodings.v 的 ALU_*）。n6b717253 = nf5ff5979 的值，n506bc96e = na9851399 的值或扩展后的立即数。
// 加运算：instruction_encodings.v 加 ALU_XXX，这里加一个 case。需要循环的（数 1 的个数、按位翻转…）用 for：
//     `ALU_XXX: begin
//         nca0f91ed = 0;
//         for (n963c02dc = 0; n963c02dc < 32; n963c02dc = n963c02dc + 1) nca0f91ed = nca0f91ed + n6b717253[n963c02dc];
//         ndb38b631 = nca0f91ed;
//     end
// 有符号比较写 $signed(n6b717253) < $signed(n506bc96e)。
`include "instruction_encodings.v"
module co_integer_alu (
    input  wire [31:0] n6b717253,
    input  wire [31:0] n506bc96e,
    input  wire [ 3:0] n9b171e93,
    output reg  [31:0] ndb38b631
);
    integer n963c02dc;     // for 循环用
    integer nca0f91ed;   // 计数用

    always @(*) begin
        case (n9b171e93)
            `n9f1397aa: ndb38b631 = n6b717253 + n506bc96e;
            `ne1da17d8: ndb38b631 = n6b717253 - n506bc96e;
            `n039b7bc7:  ndb38b631 = n6b717253 | n506bc96e;
            `n0865000a: ndb38b631 = n506bc96e << 16;
            default:  ndb38b631 = 32'h0;
        endcase
    end
endmodule
