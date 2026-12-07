`include "fa8a50335.v"
module nea0f4091 (
    input  wire [31:0] n8de1ef6d,
    output wire [31:0] ne104a5f4
);
    reg [31:0] nd3fa610b [0:`n7953794f-1];

    initial begin
        $readmemh("code.txt", nd3fa610b);
    end

    assign ne104a5f4 = nd3fa610b[(n8de1ef6d - `n28d0d52a) >> 2];
endmodule
