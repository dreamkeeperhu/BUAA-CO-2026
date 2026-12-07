`include "fe26ec788.v"
module n6f6a31ff (
    input  wire        n7fd971d6,
    input  wire [31:0] nbff10d0b,
    input  wire [31:0] nd90e24dc,
    input  wire [31:0] n77f53680,
    input  wire [31:0] n1adc5c79,
    input  wire [31:0] n755106ad,
    input  wire [31:0] n6baaed05,
    input  wire [31:0] n1b277e74,
    output wire        n1fcfc924,
    output wire [ 4:0] ncd731886,
    output wire [31:0] n5b8825de
);
    wire       n7f2af3c2;
    wire [3:0] nddbe6a25;
    wire [3:0] n76b9ded2;
    wire [4:0] ne2481234 = nbff10d0b[25:21];
    wire [4:0] nea89b91e = nbff10d0b[20:16];
    wire [4:0] n511f60d0 = nbff10d0b[15:11];

    n88ae450b n714e7c3f (
        .nbff10d0b        (nbff10d0b),
        .n1fcfc924       (n7f2af3c2),
        .nddbe6a25 (nddbe6a25),
        .n76b9ded2(n76b9ded2)
    );

    assign n1fcfc924    = n7fd971d6 & n7f2af3c2;
    assign ncd731886  = (nddbe6a25 == `n1f4f51f9) ? n511f60d0
                     : (nddbe6a25 == `n1f70711c) ? 5'b11111
                     : (nddbe6a25 == `nd4be3c0f) ? ne2481234
                     :                                  nea89b91e;
    assign n5b8825de = (n76b9ded2 == `n17974098)  ? n6baaed05
                     : (n76b9ded2 == `n1b60fbea) ? nd90e24dc + 8
                     : (n76b9ded2 == `nc0cc9026) ? nd90e24dc + 4
                     : (n76b9ded2 == `n7182dd1b) ? n77f53680
                     : (n76b9ded2 == `n5b01a3c9) ? n1adc5c79
                     : (n76b9ded2 == `n90181702) ? n1b277e74
                     :                                     n755106ad;
endmodule
