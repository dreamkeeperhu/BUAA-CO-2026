`include "fe26ec788.v"
module n3e7b8e1a (
    input  wire        clk,
    input  wire        reset,
    input  wire [31:0] nb0038f1b,
    input  wire        valid_e,
    input  wire [31:0] n5f770625,
    input  wire [31:0] nd5b96080,
    output wire [31:0] alu_out_e,
    output wire [31:0] n548b1035,
    output wire [31:0] nab0a7199,
    output wire        ne92d0950,
    output wire        na3ca239b
);
    wire [3:0]  ne4e964e6;
    wire [3:0]  n9d3a2cc0;
    wire [3:0]  nad5844b1;
    wire [3:0]  n51d18e37;
    wire [3:0]  n483210d3;
    wire [15:0] n1677802e = nb0038f1b[15:0];
    wire [31:0] nac8560d4;
    wire [31:0] n13ce2608;
    wire [31:0] n430bcaf4;

    n88ae450b n714e7c3f (
        .nbff10d0b    (nb0038f1b),
        .ne4e964e6   (ne4e964e6),
        .n9d3a2cc0(n9d3a2cc0),
        .nad5844b1   (nad5844b1),
        .n51d18e37   (n51d18e37),
        .n483210d3(n483210d3)
    );

    assign nac8560d4 = (ne4e964e6 == `n6b9b85c3) ? {{16{n1677802e[15]}}, n1677802e} : {16'h0, n1677802e};
    assign n13ce2608 = (n9d3a2cc0 == `n28db7bce) ? nac8560d4 : nd5b96080;

    nf3159f9c nc23ad90b (
        .n0cd2beb7 (n5f770625),
        .n1bf879db (n13ce2608),
        .n293b1d47(nad5844b1),
        .ncb9f8296 (n430bcaf4)
    );

    na6f72c45 n7e2edcb4 (
        .clk  (clk),
        .reset(reset),
        .n0cd2beb7    (n5f770625),
        .n1bf879db    (nd5b96080),
        .n293b1d47   (valid_e ? n51d18e37 : `nf2fe3ec1),
        .n677c97f1(ne92d0950),
        .n8d611c00 (na3ca239b),
        .n46887bd2   (n548b1035),
        .na859f9c4   (nab0a7199)
    );

    assign alu_out_e = (n483210d3 == `n0a4685fe) ? n548b1035
                     : (n483210d3 == `n47b38f8c) ? nab0a7199
                     :                            n430bcaf4;
endmodule
