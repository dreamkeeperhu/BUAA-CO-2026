`include "fe26ec788.v"
module nf3159f9c (
    input  wire [31:0] n0cd2beb7,
    input  wire [31:0] n1bf879db,
    input  wire [ 3:0] n293b1d47,
    output reg  [31:0] ncb9f8296
);
    integer n98ac43b8;
    integer n23653152;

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
