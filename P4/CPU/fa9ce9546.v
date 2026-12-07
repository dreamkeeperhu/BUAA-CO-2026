`include "fe86ab68c.v"
module n52cfb2e9 (
    input  wire [31:0] n6b717253,
    input  wire [31:0] n506bc96e,
    input  wire [ 3:0] n9b171e93,
    output reg  [31:0] ndb38b631
);
    integer n963c02dc;
    integer nca0f91ed;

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
