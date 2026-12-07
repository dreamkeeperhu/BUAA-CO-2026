`include "fe86ab68c.v"
module nfcf2c79f (
    input  wire [31:0] nd85b7c2f,
    output wire [31:0] n8d9db60d
);
    reg [31:0] n9b9535dd [0:`n4211f2d4-1];

    initial begin
        $readmemh("code.txt", n9b9535dd);
    end

    assign n8d9db60d = n9b9535dd[(nd85b7c2f - `n287c8b07) >> 2];
endmodule
