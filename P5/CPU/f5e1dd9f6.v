`include "fa8a50335.v"
module nc3ce8df8 (
    input  wire        n9a45e36e,
    input  wire [31:0] ne104a5f4,
    input  wire [31:0] n24851990,
    input  wire [31:0] n93752459,
    input  wire [31:0] n4ba2eb73,
    input  wire [31:0] n407c7bb7,
    input  wire [31:0] n71cff8c7,
    input  wire [31:0] n6271c382,
    output wire        nb8891b01,
    output wire [ 4:0] ndd032bf6,
    output wire [31:0] n14e66ea8
);
    wire       n3db57cd2;
    wire [3:0] n6767de0a;
    wire [3:0] n87416039;
    wire [4:0] n50529732 = ne104a5f4[25:21];
    wire [4:0] n170a4080 = ne104a5f4[20:16];
    wire [4:0] n70d14ccb = ne104a5f4[15:11];

    n61914dad n4a0d64bc (
        .ne104a5f4        (ne104a5f4),
        .nb8891b01       (n3db57cd2),
        .n6767de0a (n6767de0a),
        .n87416039(n87416039)
    );

    assign nb8891b01    = n9a45e36e & n3db57cd2;
    assign ndd032bf6  = (n6767de0a == `nff9e50dd) ? n70d14ccb
                     : (n6767de0a == `n3689cd6a) ? 5'b11111
                     : (n6767de0a == `n7c9e812e) ? n50529732
                     :                                  n170a4080;
    assign n14e66ea8 = (n87416039 == `n49553e18)  ? n71cff8c7
                     : (n87416039 == `n37a03f75) ? n24851990 + 8
                     : (n87416039 == `ne4518a9f) ? n24851990 + 4
                     : (n87416039 == `n71b9cea7) ? n93752459
                     : (n87416039 == `n1c2d7588) ? n4ba2eb73
                     : (n87416039 == `n4884b359) ? n6271c382
                     :                                     n407c7bb7;
endmodule
