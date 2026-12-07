`include "f78401b62.v"
module nb069b4e3 (
    input  wire        clk,
    input  wire        reset,
    input  wire [31:0] n6abf30d2,
    input  wire        valid_e,
    input  wire        nbc8ac99e,
    input  wire [31:0] n3c627373,
    input  wire [31:0] nd8f32d0b,
    output wire [31:0] alu_out_e,
    output wire [31:0] n91f94392,
    output wire [31:0] n904c2213,
    output wire        nd2b142b3,
    output wire        n3d5f27d9,
    output wire        n3fa34b46,
    output wire        n1eb2b2fa,
    output wire        n056046d3
);
    wire [3:0]  n705d2599;
    wire [3:0]  n1dc6688a;
    wire [3:0]  nfe46dc5e;
    wire [3:0]  n47377a1c;
    wire [3:0]  n4c8b47b0;
    wire [15:0] nb601d985 = n6abf30d2[15:0];
    wire [31:0] n3e4b13d5;
    wire [31:0] n12b353dd;
    wire [31:0] nfd5fcab7;
    wire        n469307a5;
    wire        na7cd0917;
    wire        n7fae989b;
    wire [32:0] n2e056a21;

    n049ab2ff n8df19f4e (
        .n2e908232    (n6abf30d2),
        .n705d2599   (n705d2599),
        .n1dc6688a(n1dc6688a),
        .nfe46dc5e   (nfe46dc5e),
        .n47377a1c   (n47377a1c),
        .n4c8b47b0(n4c8b47b0),
        .n469307a5   (n469307a5),
        .na7cd0917     (na7cd0917),
        .n7fae989b    (n7fae989b)
    );

    assign n3e4b13d5 = (n705d2599 == `nbcdb31fb) ? {{16{nb601d985[15]}}, nb601d985} : {16'h0, nb601d985};
    assign n12b353dd = (n1dc6688a == `nb437ee01) ? n3e4b13d5 : nd8f32d0b;

    assign n2e056a21      = (nfe46dc5e == `n017797cb) ? {n3c627373[31], n3c627373} - {n12b353dd[31], n12b353dd}
                  :                        {n3c627373[31], n3c627373} + {n12b353dd[31], n12b353dd};
    assign n3fa34b46   = valid_e && n469307a5 && (n2e056a21[32] != n2e056a21[31]);
    assign n1eb2b2fa = valid_e && na7cd0917   && (n2e056a21[32] != n2e056a21[31]);
    assign n056046d3 = valid_e && n7fae989b  && (n2e056a21[32] != n2e056a21[31]);

    nb461cc3e nea497106 (
        .n8d136a39 (n3c627373),
        .nbab5f49f (n12b353dd),
        .n9f5e0262(nfe46dc5e),
        .n85af495b (nfd5fcab7)
    );

    n22cfe78f ne1e47fac (
        .clk  (clk),
        .reset(reset),
        .n8d136a39    (n3c627373),
        .nbab5f49f    (nd8f32d0b),
        .n9f5e0262   ((valid_e && nbc8ac99e) ? n47377a1c : `ndf3c7fd2),
        .n974274df(nd2b142b3),
        .n0b2846bc (n3d5f27d9),
        .n9d018261   (n91f94392),
        .n49445946   (n904c2213)
    );

    assign alu_out_e = (n4c8b47b0 == `n4dbada3b) ? n91f94392
                     : (n4c8b47b0 == `naf9a2fb1) ? n904c2213
                     :                            nfd5fcab7;
endmodule
