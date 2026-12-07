`default_nettype none
`include "fe86ab68c.v"
module mips (
    input wire clk,
    input wire reset
);

    wire [31:0] n4ee98748;
    wire [31:0] n8d9db60d;
    wire [ 4:0] nf5ff5979;
    wire [ 4:0] na9851399;
    wire [ 4:0] nfb237e8f;
    wire [15:0] n45d73f5f;
    wire [31:0] n5757d288;
    wire [31:0] n7a738a28;
    wire [31:0] n5635ed96;
    wire [31:0] nad6a07e2;
    wire [31:0] n3e110ab8;

    wire [ 3:0] na3a95207;
    wire [ 3:0] nd7cd64b4;
    wire [ 3:0] nfdce456e;
    wire        n540d1e68;
    wire [ 3:0] n68c43edf;
    wire [ 3:0] nd72bfd55;
    wire [ 3:0] nf2ab0ac6;

    wire [31:0] n93de4582;
    wire [31:0] nf9811c87;
    wire        neda97e74;
    wire        n7275ee82;

    wire [31:0] n963bb004;
    wire [31:0] n104e465d;
    wire [31:0] n8fa2714a;
    wire [31:0] n9d182dbf;

    wire [31:0] n836d60f5;
    wire        n89d8032a;
    wire [31:0] nffdd2e6e;
    wire [31:0] ndc22c50d;
    wire [31:0] n2f5aa544;

    wire        n37c0d586;
    wire [ 4:0] n0c058617;
    wire [31:0] n1555f25a;
    wire        nbdad3560;
    wire [ 4:0] n5b206819;
    wire [31:0] nc003c219;

    n43630190 nc8fd1a0c (
        .n8d9db60d    (n8d9db60d),
        .na3a95207(na3a95207),
        .nd7cd64b4   (nd7cd64b4),
        .nfdce456e   (nfdce456e),
        .n89d8032a    (n540d1e68),
        .n68c43edf   (n68c43edf),
        .nd72bfd55   (nd72bfd55),
        .nf2ab0ac6    (nf2ab0ac6)
    );

    n4ee98748 nb0e0005e (
        .clk  (clk),
        .reset(reset),
        .n3e110ab8  (n3e110ab8),
        .n4ee98748   (n4ee98748)
    );

    nfcf2c79f n5577989f (
        .nd85b7c2f (n4ee98748),
        .n8d9db60d(n8d9db60d)
    );

    assign nf5ff5979       = n8d9db60d[25:21];
    assign na9851399       = n8d9db60d[20:16];
    assign nfb237e8f       = n8d9db60d[15:11];
    assign n45d73f5f    = n8d9db60d[15:0];
    assign n5757d288      = n4ee98748 + 4;
    assign n7a738a28 = n5757d288 + {{14{n45d73f5f[15]}}, n45d73f5f, 2'h0};
    assign n5635ed96 = {n5757d288[31:28], n8d9db60d[25:0], 2'h0};

    assign nad6a07e2 = (n68c43edf == `ncfab6adb && n7275ee82) ? n7a738a28
                   : (n68c43edf == `n9a0be7d9)               ? n93de4582
                   : (n68c43edf == `n50172034)              ? n5635ed96
                   :                                     n5757d288;

    n4294b247 ndf6abd37 (
        .clk  (clk),
        .reset(reset),
        .n9cc7da88   (nf5ff5979),
        .n4a35d133   (na9851399),
        .n93de4582  (n93de4582),
        .nf9811c87  (nf9811c87),
        .n010ef750   (n5b206819),
        .nc49a71b8   (nc003c219),
        .n9a330529   (nbdad3560)
    );

    ne5614667 n56e1f220 (
        .n6b717253   (n93de4582),
        .n506bc96e   (nf9811c87),
        .n9b171e93  (nd72bfd55),
        .nde9790f8(neda97e74)
    );

    assign n963bb004 = (nfdce456e == `n970cbd70) ? {{16{n45d73f5f[15]}}, n45d73f5f} : {16'h0, n45d73f5f};
    assign n104e465d = (na3a95207 == `n1dc3ca36) ? n963bb004 : nf9811c87;

    n52cfb2e9 nc71c17e7 (
        .n6b717253 (n93de4582),
        .n506bc96e (n104e465d),
        .n9b171e93(nd7cd64b4),
        .ndb38b631 (n8fa2714a)
    );

    n08d9f11d n7c5b24ab (
        .clk  (clk),
        .reset(reset),
        .n9a330529   (n89d8032a),
        .nd85b7c2f (n836d60f5),
        .nc49a71b8   (nffdd2e6e),
        .nfb237e8f   (ndc22c50d)
    );

    nea8810c3 n804c6a3a (
        .n8d9db60d    (n8d9db60d),
        .n4ee98748       (n4ee98748),
        .n93de4582      (n93de4582),
        .nf9811c87      (nf9811c87),
        .n9d182dbf  (n9d182dbf),
        .n2f5aa544 (n2f5aa544),
        .nbdad3560   (n37c0d586),
        .n5b206819 (n0c058617),
        .nc003c219(n1555f25a)
    );

    assign n7275ee82    = neda97e74;
    assign n3e110ab8       = nad6a07e2;
    assign n9d182dbf   = n8fa2714a;
    assign n836d60f5   = n9d182dbf;
    assign n89d8032a     = n540d1e68;
    assign nffdd2e6e  = nf9811c87;
    assign n2f5aa544  = ndc22c50d;
    assign nbdad3560    = n37c0d586;
    assign n5b206819  = n0c058617;
    assign nc003c219 = n1555f25a;

    always @(posedge clk) begin
        if (!reset && nbdad3560 && n5b206819 != 0) begin
            $display("@%h: $%d <= %h", n4ee98748, n5b206819, nc003c219);
        end
        if (!reset && n89d8032a) begin
            $display("@%h: *%h <= %h", n4ee98748, n836d60f5, nffdd2e6e);
        end
    end
endmodule
`default_nettype wire
