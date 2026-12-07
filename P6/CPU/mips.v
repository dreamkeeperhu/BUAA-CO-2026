`default_nettype none
`include "fe26ec788.v"
module mips (
    input  wire        clk,
    input  wire        reset,
    output wire [31:0] i_inst_addr,
    input  wire [31:0] i_inst_rdata,
    output wire [31:0] m_data_addr,
    input  wire [31:0] m_data_rdata,
    output wire [31:0] m_data_wdata,
    output wire [ 3:0] m_data_byteen,
    output wire [31:0] m_inst_addr,
    output wire        w_grf_we,
    output wire [ 4:0] w_grf_addr,
    output wire [31:0] w_grf_wdata,
    output wire [31:0] w_inst_addr
);

    wire [31:0] nace81c66;
    wire [31:0] nadacb1c7;
    wire        n671c90d0;
    wire [31:0] n25d67647;
    wire [31:0] n2b97b918;

    wire [31:0] pc_d;
    wire [31:0] n14ea1ec9;
    wire        valid_d;
    wire [ 4:0] n8e7ba2df;
    wire [ 4:0] nbd405c0b;
    wire [ 4:0] nbea212fe;
    wire [15:0] n52a59f96;
    wire [31:0] n6067e5ec;
    wire [31:0] n344d8323;
    wire [31:0] rd1_d_fwd;
    wire [31:0] rd2_d_fwd;
    wire [ 3:0] n211f754b;
    wire [ 3:0] n98a91920;
    wire [ 3:0] n2b0c3f33;
    wire [ 1:0] n1bcfb1fc;
    wire [ 1:0] n02aad5cf;
    wire        nc87ced0f;
    wire [31:0] n6d69cfa5;
    wire [31:0] n6848daaf;
    wire [31:0] nddbf9886;
    wire        n7f967cff;
    wire        nb1f8f466;
    wire        n5bd10e0a;
    wire        ncac0edfd;
    wire [31:0] nc499772c;
    wire [31:0] n62bf9731;
    wire [ 4:0] nd0102402;
    wire [ 1:0] nc4fb640b;
    wire [31:0] n4dfcd6cd;
    wire [31:0] nefd1ef6b;

    wire [31:0] pc_e;
    wire [31:0] nb0038f1b;
    wire        valid_e;
    wire [ 4:0] n5900c4e2;
    wire [ 4:0] n3863b58e;
    wire [ 4:0] ne2ad2bb7;
    wire [31:0] n5f770625;
    wire [31:0] nd5b96080;
    wire [31:0] rd1_e_fwd;
    wire [31:0] rd2_e_fwd;
    wire [ 3:0] n414c2698;
    wire [ 3:0] n2fe445f2;
    wire [ 1:0] nc17a2111;
    wire        n84a778ec;
    wire        n4c5aa80f;
    wire [31:0] nf7969380;
    wire [31:0] n77c9edb5;
    wire [31:0] n20a86ece;
    wire [31:0] n3e2ab23d;
    wire [ 4:0] n95527b81;
    wire [31:0] n8496b42e;
    wire [31:0] n1cea30fe;
    wire [31:0] nc33ef41f;
    wire [31:0] alu_out_e;
    wire [31:0] n548b1035;
    wire [31:0] nab0a7199;
    wire        ne92d0950;
    wire        na3ca239b;
    wire        nd8dadf2a;
    wire        ne68b90d4;
    wire [ 4:0] nce9592c6;
    wire        n08ecb107;
    wire [ 4:0] nbf1201f0;
    wire [ 4:0] n0139713d;
    wire        nbd52084d;
    wire [31:0] nfda2f1cc;
    wire [31:0] n124070fe;
    wire [31:0] nce1ff217;

    wire [31:0] pc_m;
    wire [31:0] nb2bd9d65;
    wire        valid_m;
    wire [ 4:0] nc4790300;
    wire [ 4:0] nc4a7a1e1;
    wire [ 4:0] n17fc2697;
    wire [31:0] nc033afa0;
    wire [31:0] n6731fedc;
    wire [31:0] nbffb35f1;
    wire [31:0] rd2_m_fwd;
    wire [31:0] n5bfdac5d;
    wire [ 3:0] n6ebe6b05;
    wire [ 3:0] n5fe069fe;
    wire [ 1:0] nd0eaa31e;
    wire [ 1:0] n878b0004;
    wire        na73d187e;
    wire        nf278d21d;
    wire [31:0] n9668925f;
    wire [31:0] n9ffdb950;
    wire [31:0] ndafcc84d;
    wire [31:0] n4fe1c12d;
    wire [ 4:0] n10efb849;
    wire [31:0] na37bc9a7;
    wire [31:0] n999ff088;
    wire        n75e97b9a;
    wire [ 3:0] n7f0bcc02;
    wire        n7225d904;
    wire        n4c6cd41e;
    wire [31:0] dm_addr_m;
    wire [31:0] nc48e8b0a;
    wire [ 3:0] ncadfe1e3;
    wire [ 3:0] n3a3c928b;
    wire [31:0] dm_rdata_m_raw;
    wire [31:0] n1fcb7338;
    wire        n11cb8f06;
    wire [ 4:0] nbfe5697b;
    wire [31:0] ne381ff39;
    wire        n8651bea0;
    wire [ 4:0] n70e8c39c;
    wire [31:0] n0dacd15b;
    wire [ 4:0] n3fe7072f;
    wire        na8cca039;
    wire [31:0] nf7893302;
    wire [31:0] n4d450a7e;
    wire [31:0] n45041911;

    wire [31:0] pc_w;
    wire [31:0] ne6c0d8e1;
    wire        valid_w;
    wire [ 4:0] n66aaf242;
    wire [ 4:0] nfe1718cf;
    wire [ 4:0] n608589b7;
    wire [31:0] nc73facde;
    wire [31:0] n21ecf4bc;
    wire [31:0] nb1512d90;
    wire [31:0] nf79cd7af;
    wire [ 3:0] n540c6241;
    wire [ 3:0] n0975bd57;
    wire        n4fc2077c;
    wire        na2520088;
    wire [31:0] ne33e8724;
    wire [31:0] n68392aff;
    wire [31:0] nca1a0a52;
    wire [31:0] n4ad4bf93;
    wire [ 4:0] ne6a12d69;
    wire [31:0] nd363f066;
    wire        n493972e7;
    wire [ 4:0] n2ddbbf80;
    wire [31:0] n1f6fb383;
    wire        grf_we_w;
    wire [ 4:0] grf_addr_w;
    wire [31:0] grf_wdata_w;

    wire stall;
    wire nbf14c785, n00f3653c, ne9097c68, n673a7602, n1e003abe, n761ef98b;
    wire na4caa048;
    wire n9b55b2a8;

    assign nfda2f1cc = (32'h1 << nbf1201f0) | (32'h1 << n0139713d) | {32{nbd52084d}};
    assign nf7893302 = (32'h1 << n70e8c39c) | (32'h1 << n3fe7072f) | {32{na8cca039}};
    assign nce1ff217 = nfda2f1cc | n124070fe;
    assign n45041911 = nf7893302 | n4d450a7e;
    assign nbf14c785 = n08ecb107 && n8e7ba2df != 0 && nc17a2111 > n1bcfb1fc && nce1ff217[n8e7ba2df];
    assign n00f3653c = n08ecb107 && nbd405c0b != 0 && nc17a2111 > n02aad5cf && nce1ff217[nbd405c0b];
    assign ne9097c68 = n08ecb107 && nd0102402 != 0 && nc17a2111 > nc4fb640b && nce1ff217[nd0102402];
    assign n673a7602 = n8651bea0 && n8e7ba2df != 0 && n878b0004 > n1bcfb1fc && n45041911[n8e7ba2df];
    assign n1e003abe = n8651bea0 && nbd405c0b != 0 && n878b0004 > n02aad5cf && n45041911[nbd405c0b];
    assign n761ef98b = n8651bea0 && nd0102402 != 0 && n878b0004 > nc4fb640b && n45041911[nd0102402];

    assign na4caa048  = nc87ced0f && (na3ca239b || ne92d0950);
    assign nd8dadf2a = valid_e && nb0038f1b[31:26] == `nd765bd3a && (nb0038f1b[5:0] == `ned6162fb || nb0038f1b[5:0] == `n344253ce);
    assign stall = nbf14c785 || n00f3653c || ne9097c68 || n673a7602 || n1e003abe || n761ef98b || na4caa048 || n9b55b2a8;

    assign i_inst_addr   = nace81c66;
    assign nadacb1c7       = i_inst_rdata;
    assign m_data_addr   = dm_addr_m;
    assign m_data_byteen = n3a3c928b;
    assign m_inst_addr   = pc_m;
    assign w_grf_we      = grf_we_w;
    assign w_grf_addr    = grf_addr_w;
    assign w_grf_wdata   = grf_wdata_w;
    assign w_inst_addr   = pc_w;

    assign n25d67647 = (n98a91920 == `na714b29b && nb1f8f466) ? n6848daaf
                   : (n98a91920 == `ndd714b67)                 ? rd1_d_fwd
                   : (n98a91920 == `n277fb7db)                ? nddbf9886
                   :                                         nace81c66 + 4;
    assign n671c90d0 = ~n5bd10e0a;

    n4768aaef nd68d8219 (
        .clk  (clk),
        .reset(reset),
        .n3d1f5ca3   (~stall),
        .n2b97b918  (n2b97b918),
        .nace81c66 (nace81c66)
    );

    n499e0cae n93ea3596 (
        .clk    (clk),
        .reset  (reset),
        .n063a28f0  (1'h0),
        .n3d1f5ca3     (~stall),
        .nace81c66   (nace81c66),
        .nadacb1c7(nadacb1c7),
        .n671c90d0(n671c90d0),
        .pc_d   (pc_d),
        .n14ea1ec9(n14ea1ec9),
        .valid_d(valid_d)
    );

    assign nbea212fe       = n14ea1ec9[15:11];
    assign n52a59f96    = n14ea1ec9[15:0];
    assign n6d69cfa5      = pc_d + 4;
    assign n6848daaf = n6d69cfa5 + {{14{n52a59f96[15]}}, n52a59f96, 2'h0};
    assign nddbf9886 = {n6d69cfa5[31:28], n14ea1ec9[25:0], 2'h0};

    nd76d2ae9 n19e78ca3 (
        .clk        (clk),
        .reset      (reset),
        .n14ea1ec9    (n14ea1ec9),
        .valid_d    (valid_d),
        .grf_we_w   (grf_we_w),
        .grf_addr_w (grf_addr_w),
        .grf_wdata_w(grf_wdata_w),
        .n8e7ba2df       (n8e7ba2df),
        .nbd405c0b       (nbd405c0b),
        .n6067e5ec      (n6067e5ec),
        .n344d8323      (n344d8323),
        .nd0102402       (nd0102402),
        .n4dfcd6cd      (n4dfcd6cd),
        .n98a91920   (n98a91920),
        .n2b0c3f33   (n2b0c3f33),
        .n1bcfb1fc  (n1bcfb1fc),
        .n02aad5cf  (n02aad5cf),
        .nc87ced0f  (nc87ced0f),
        .n211f754b    (n211f754b)
    );

    assign rd1_d_fwd = (n8e7ba2df == 0)                                    ? 32'h0
                     : (n8e7ba2df == n70e8c39c && n8651bea0 && n878b0004 == 0) ? n0dacd15b
                     : (n8e7ba2df == grf_addr_w && grf_we_w)               ? grf_wdata_w
                     :                                                  n6067e5ec;
    assign rd2_d_fwd = (nbd405c0b == 0)                                    ? 32'h0
                     : (nbd405c0b == n70e8c39c && n8651bea0 && n878b0004 == 0) ? n0dacd15b
                     : (nbd405c0b == grf_addr_w && grf_we_w)               ? grf_wdata_w
                     :                                                  n344d8323;
    assign nefd1ef6b = (nd0102402 == 0)                                    ? 32'h0
                     : (nd0102402 == n70e8c39c && n8651bea0 && n878b0004 == 0) ? n0dacd15b
                     : (nd0102402 == grf_addr_w && grf_we_w)               ? grf_wdata_w
                     :                                                  n4dfcd6cd;

    n46c051e2 nd62ad36a (
        .n0cd2beb7   (rd1_d_fwd),
        .n1bf879db   (rd2_d_fwd),
        .n293b1d47  (n2b0c3f33),
        .nf7cc9d39(n7f967cff)
    );

    n7d367675 n8c6e89d1 (
        .clk    (clk),
        .reset  (reset),
        .n063a28f0  (stall),
        .n3d1f5ca3     (1'h1),
        .pc_d   (pc_d),
        .n14ea1ec9(n14ea1ec9),
        .valid_d(valid_d),
        .n6067e5ec  (rd1_d_fwd),
        .n344d8323  (rd2_d_fwd),
        .ncac0edfd (ncac0edfd),
        .nc499772c  (nc499772c),
        .n62bf9731 (n62bf9731),
        .nd0102402   (nd0102402),
        .n4dfcd6cd  (nefd1ef6b),
        .pc_e   (pc_e),
        .nb0038f1b(nb0038f1b),
        .valid_e(valid_e),
        .n5f770625  (n5f770625),
        .nd5b96080  (nd5b96080),
        .n4c5aa80f (n84a778ec),
        .n95527b81   (n95527b81),
        .n8496b42e  (n8496b42e),
        .n77c9edb5  (nf7969380),
        .n3e2ab23d (n20a86ece)
    );

    assign n5900c4e2 = nb0038f1b[25:21];
    assign n3863b58e = nb0038f1b[20:16];
    assign ne2ad2bb7 = nb0038f1b[15:11];

    n88ae450b n1a2ad1b6 (
        .nbff10d0b (nb0038f1b),
        .n607b0dc5  (nc17a2111),
        .n2a216568 (n414c2698)
    );
    assign n2fe445f2 = valid_e ? n414c2698 : 4'b0;

    assign rd1_e_fwd = (n5900c4e2 == 0)                                    ? 32'h0
                     : (n5900c4e2 == n70e8c39c && n8651bea0 && n878b0004 == 0) ? n0dacd15b
                     : (n5900c4e2 == grf_addr_w && grf_we_w)               ? grf_wdata_w
                     :                                                  n5f770625;
    assign rd2_e_fwd = (n3863b58e == 0)                                    ? 32'h0
                     : (n3863b58e == n70e8c39c && n8651bea0 && n878b0004 == 0) ? n0dacd15b
                     : (n3863b58e == grf_addr_w && grf_we_w)               ? grf_wdata_w
                     :                                                  nd5b96080;
    assign n1cea30fe = (n95527b81 == 0)                                    ? 32'h0
                     : (n95527b81 == n70e8c39c && n8651bea0 && n878b0004 == 0) ? n0dacd15b
                     : (n95527b81 == grf_addr_w && grf_we_w)               ? grf_wdata_w
                     :                                                  n8496b42e;

    n3e7b8e1a na65e3ca6 (
        .clk        (clk),
        .reset      (reset),
        .nb0038f1b    (nb0038f1b),
        .valid_e    (valid_e),
        .n5f770625      (rd1_e_fwd),
        .nd5b96080      (rd2_e_fwd),
        .alu_out_e  (nc33ef41f),
        .n548b1035       (n548b1035),
        .nab0a7199       (nab0a7199),
        .ne92d0950(ne92d0950),
        .na3ca239b   (na3ca239b)
    );

    n6f6a31ff ne4954309 (
        .n7fd971d6    (valid_e),
        .nbff10d0b    (nb0038f1b),
        .nd90e24dc       (pc_e),
        .n77f53680      (32'h0),
        .n1adc5c79      (32'h0),
        .n755106ad  (32'h0),
        .n6baaed05 (32'h0),
        .n1b277e74      (32'h0),
        .n1fcfc924   (ne68b90d4),
        .ncd731886 (nce9592c6),
        .n5b8825de()
    );

    n898cd0ec nf576c988 (
        .clk      (clk),
        .reset    (reset),
        .n063a28f0    (1'h0),
        .n3d1f5ca3       (1'h1),
        .pc_e     (pc_e),
        .nb0038f1b  (nb0038f1b),
        .valid_e  (valid_e),
        .alu_out_e(alu_out_e),
        .n5f770625    (rd1_e_fwd),
        .nd5b96080    (rd2_e_fwd),
        .n4c5aa80f   (n4c5aa80f),
        .n77c9edb5    (n77c9edb5),
        .n3e2ab23d   (n3e2ab23d),
        .n95527b81     (n95527b81),
        .n8496b42e    (n1cea30fe),
        .pc_m     (pc_m),
        .nb2bd9d65  (nb2bd9d65),
        .valid_m  (valid_m),
        .n5bfdac5d(n5bfdac5d),
        .nc033afa0    (nc033afa0),
        .n6731fedc    (n6731fedc),
        .nf278d21d   (na73d187e),
        .n10efb849     (n10efb849),
        .na37bc9a7    (na37bc9a7),
        .n9ffdb950    (n9668925f),
        .n4fe1c12d   (ndafcc84d)
    );

    assign nc4790300 = nb2bd9d65[25:21];
    assign nc4a7a1e1 = nb2bd9d65[20:16];
    assign n17fc2697 = nb2bd9d65[15:11];

    n88ae450b n2d88b969 (
        .nbff10d0b (nb2bd9d65),
        .n607b0dc5  (nd0eaa31e),
        .n93d34310 (n75e97b9a),
        .n04fb6848 (n7f0bcc02),
        .n2a216568 (n6ebe6b05)
    );
    assign n5fe069fe     = valid_m ? n6ebe6b05 : 4'b0;
    assign n878b0004      = (nd0eaa31e == 0) ? 2'b0 : nd0eaa31e - 2'b1;
    assign n7225d904 = valid_m & n75e97b9a;

    assign nbffb35f1 = (nc4790300 == 0)                      ? 32'h0
                     : (nc4790300 == grf_addr_w && grf_we_w) ? grf_wdata_w
                     :                                    nc033afa0;
    assign rd2_m_fwd = (nc4a7a1e1 == 0)                      ? 32'h0
                     : (nc4a7a1e1 == grf_addr_w && grf_we_w) ? grf_wdata_w
                     :                                    n6731fedc;
    assign n999ff088 = (n10efb849 == 0)                      ? 32'h0
                     : (n10efb849 == grf_addr_w && grf_we_w) ? grf_wdata_w
                     :                                    na37bc9a7;

    n0a7ef293 nf4324956 (
        .n93249572     (dm_addr_m),
        .n04fb6848    (n7f0bcc02),
        .n7f2af3c2       (n4c6cd41e),
        .n061248c0    (nc48e8b0a),
        .nc9970214 (m_data_rdata),
        .n807ebc60   (ncadfe1e3),
        .nd43ff5fe(m_data_wdata),
        .n52aa92b1    (dm_rdata_m_raw)
    );

    n6f6a31ff n63b9ee51 (
        .n7fd971d6    (valid_m),
        .nbff10d0b    (nb2bd9d65),
        .nd90e24dc       (pc_m),
        .n77f53680      (nbffb35f1),
        .n1adc5c79      (rd2_m_fwd),
        .n755106ad  (n5bfdac5d),
        .n6baaed05 (32'h0),
        .n1b277e74      (n9ffdb950),
        .n1fcfc924   (n11cb8f06),
        .ncd731886 (nbfe5697b),
        .n5b8825de(ne381ff39)
    );

    nabef697d ndd4ac05a (
        .clk       (clk),
        .reset     (reset),
        .n063a28f0     (1'h0),
        .n3d1f5ca3        (1'h1),
        .pc_m      (pc_m),
        .nb2bd9d65   (nb2bd9d65),
        .valid_m   (valid_m),
        .n5bfdac5d (n5bfdac5d),
        .n1fcb7338(n1fcb7338),
        .nc033afa0     (nbffb35f1),
        .n6731fedc     (rd2_m_fwd),
        .nf278d21d    (nf278d21d),
        .n9ffdb950     (n9ffdb950),
        .n4fe1c12d    (n4fe1c12d),
        .n10efb849      (n10efb849),
        .na37bc9a7     (n999ff088),
        .pc_w      (pc_w),
        .ne6c0d8e1   (ne6c0d8e1),
        .valid_w   (valid_w),
        .nb1512d90 (nb1512d90),
        .nf79cd7af(nf79cd7af),
        .nc73facde     (nc73facde),
        .n21ecf4bc     (n21ecf4bc),
        .na2520088    (n4fc2077c),
        .ne6a12d69      (ne6a12d69),
        .nd363f066     (nd363f066),
        .n68392aff     (ne33e8724),
        .n4ad4bf93    (nca1a0a52)
    );

    assign n66aaf242 = ne6c0d8e1[25:21];
    assign nfe1718cf = ne6c0d8e1[20:16];
    assign n608589b7 = ne6c0d8e1[15:11];

    n88ae450b n38ddd920 (
        .nbff10d0b (ne6c0d8e1),
        .n2a216568 (n540c6241)
    );
    assign n0975bd57 = valid_w ? n540c6241 : 4'b0;

    n6f6a31ff n0b1b1fff (
        .n7fd971d6    (valid_w),
        .nbff10d0b    (ne6c0d8e1),
        .nd90e24dc       (pc_w),
        .n77f53680      (nc73facde),
        .n1adc5c79      (n21ecf4bc),
        .n755106ad  (nb1512d90),
        .n6baaed05 (nf79cd7af),
        .n1b277e74      (n68392aff),
        .n1fcfc924   (n493972e7),
        .ncd731886 (n2ddbbf80),
        .n5b8825de(n1f6fb383)
    );

    assign nb1f8f466    = n7f967cff;
    assign n5bd10e0a   = 1'h0;
    assign n2b97b918         = n25d67647;
    assign ncac0edfd      = 1'h0;
    assign nc499772c       = 32'h0;
    assign n62bf9731      = 32'h0;
    assign n9b55b2a8 = 1'h0;
    assign nd0102402        = 5'b0;
    assign nc4fb640b   = `n8fbb7b59;

    assign n4c5aa80f             = n84a778ec;
    assign n77c9edb5              = nf7969380;
    assign n3e2ab23d             = n20a86ece;
    assign alu_out_e          = nc33ef41f;
    assign n08ecb107           = ne68b90d4;
    assign nbf1201f0         = nce9592c6;
    assign n0139713d     = 5'b0;
    assign nbd52084d = 1'h0;
    assign n124070fe         = 32'h0;

    assign nf278d21d             = na73d187e;
    assign n9ffdb950              = n9668925f;
    assign n4fe1c12d             = ndafcc84d;
    assign dm_addr_m          = n5bfdac5d;
    assign n4c6cd41e            = n7225d904;
    assign nc48e8b0a         = rd2_m_fwd;
    assign n3a3c928b        = ncadfe1e3;
    assign n1fcb7338         = dm_rdata_m_raw;
    assign n8651bea0           = n11cb8f06;
    assign n70e8c39c         = nbfe5697b;
    assign n0dacd15b        = ne381ff39;
    assign n3fe7072f     = 5'b0;
    assign na8cca039 = 1'h0;
    assign n4d450a7e         = 32'h0;

    assign na2520088      = n4fc2077c;
    assign n68392aff       = ne33e8724;
    assign n4ad4bf93      = nca1a0a52;
    assign grf_we_w    = n493972e7;
    assign grf_addr_w  = n2ddbbf80;
    assign grf_wdata_w = n1f6fb383;
endmodule
`default_nettype wire
