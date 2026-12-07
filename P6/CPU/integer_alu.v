// ALU：纯组合，n293b1d47 选运算功能（见 def.vh 的 ALU_*）。n0cd2beb7 = ne2481234 的值，n1bf879db = nea89b91e 的值或扩展后的立即数。
// 加运算：def.vh 加 ALU_XXX，这里加一个 case。需要循环的（数 1 的个数、按位翻转…）用 for：
//     `ALU_XXX: begin
//         n23653152 = 0;
//         for (n98ac43b8 = 0; n98ac43b8 < 32; n98ac43b8 = n98ac43b8 + 1) n23653152 = n23653152 + n0cd2beb7[n98ac43b8];
//         ncb9f8296 = n23653152;
//     end
// 有符号比较写 $signed(n0cd2beb7) < $signed(n1bf879db)。
`include "instruction_encodings.v"
module co_integer_alu (
    input  wire [31:0] n0cd2beb7,
    input  wire [31:0] n1bf879db,
    input  wire [ 3:0] n293b1d47,
    output reg  [31:0] ncb9f8296
);
    integer n98ac43b8;     // for 循环用
    integer n23653152;   // 计数用

    always @(*) begin
        case (n293b1d47)
            `na109d517: ncb9f8296 = n0cd2beb7 + n1bf879db;
            `nb48b64d7: ncb9f8296 = n0cd2beb7 - n1bf879db;
            `n10be8f0a:  ncb9f8296 = n0cd2beb7 | n1bf879db;
            `n929a5756: ncb9f8296 = n1bf879db << 16;
            `n00688c42: ncb9f8296 = n0cd2beb7 & n1bf879db;
            `nc450024c: ncb9f8296 = ($signed(n0cd2beb7) < $signed(n1bf879db)) ? 1 : 0;
            `necef1109: ncb9f8296 = (n0cd2beb7 < n1bf879db) ? 1 : 0;
            default:  ncb9f8296 = 32'h0;
        endcase
    end
endmodule
