`include "fa8a50335.v"
module naf61fbd7 (
    input  wire [31:0] n04c44f49,
    input  wire [31:0] nc6a8b675,
    input  wire [31:0] n6770e0d4,
    output wire [31:0] alu_out_e
);
    wire [3:0]  n6e8d35b2;
    wire [3:0]  n7daff7ad;
    wire [3:0]  nc6198961;
    wire [15:0] n7a0e48fa = n04c44f49[15:0];
    wire [31:0] n9abd0a9f;
    wire [31:0] nc16409f5;

    n61914dad n4a0d64bc (
        .ne104a5f4    (n04c44f49),
        .n6e8d35b2   (n6e8d35b2),
        .n7daff7ad(n7daff7ad),
        .nc6198961   (nc6198961)
    );

    assign n9abd0a9f = (n6e8d35b2 == `n433bd72d) ? {{16{n7a0e48fa[15]}}, n7a0e48fa} : {16'h0, n7a0e48fa};
    assign nc16409f5 = (n7daff7ad == `n3c7246d9) ? n9abd0a9f : n6770e0d4;

    n1bf800df n1b09b03e (
        .nb525722d (nc6a8b675),
        .nac635424 (nc16409f5),
        .naf955e53(nc6198961),
        .n7f78e44b (alu_out_e)
    );
endmodule
