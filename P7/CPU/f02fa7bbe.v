`default_nettype none
`include "f78401b62.v"
module nc635b1f5 (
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
    output wire [31:0] w_inst_addr,
    output wire [31:0] macroscopic_pc,
    input  wire [ 5:0] nff22a2cf
);

    wire [31:0] n41d600b0;
    wire [31:0] nf39ba98f;
    wire        n4a7c0772;
    wire [31:0] nba1ea995;
    wire [31:0] n5cd5ebc9;
    wire        na9232ff2;
    wire [ 4:0] n2c3751b3;
    wire        nb49d8532;
    wire        n03331e61;

    wire [31:0] pc_d;
    wire [31:0] n25d0323f;
    wire        valid_d;
    wire [ 4:0] nbc5be4a5;
    wire [ 4:0] n8b5d4e06;
    wire [ 4:0] nf8924a13;
    wire [15:0] n77397023;
    wire [31:0] n475b6c67;
    wire [31:0] n2d81a697;
    wire [31:0] rd1_d_fwd;
    wire [31:0] rd2_d_fwd;
    wire [ 3:0] nf306af00;
    wire [ 3:0] n2fbb1fe2;
    wire [ 3:0] nac40730c;
    wire [ 1:0] nc622cfcd;
    wire [ 1:0] n3e679472;
    wire        nc3e0f8f4;
    wire [31:0] n43a42f7a;
    wire [31:0] nb926ddcf;
    wire [31:0] ncee38340;
    wire        nc7914627;
    wire        ne1687bfe;
    wire        n1b30d426;
    wire        n314fb874;
    wire [31:0] nc501f0a8;
    wire [31:0] n7b74ab94;
    wire [ 4:0] n5ab449db;
    wire [ 1:0] n6a8c7426;
    wire [31:0] nf06234ec;
    wire [31:0] n2de45282;
    wire        nc1b5a36a;
    wire        nfd2914ce;
    wire [ 4:0] nb2299509;
    wire [ 4:0] n5fe740d7;
    wire [ 4:0] n732aacb2;

    wire [31:0] pc_e;
    wire [31:0] n6abf30d2;
    wire        valid_e;
    wire [ 4:0] n6653c22d;
    wire [ 4:0] n166e3e8c;
    wire [ 4:0] nc95b499a;
    wire [31:0] n3c627373;
    wire [31:0] nd8f32d0b;
    wire [31:0] rd1_e_fwd;
    wire [31:0] rd2_e_fwd;
    wire [ 3:0] n4d9ad01f;
    wire [ 3:0] n7e8c2c67;
    wire [ 1:0] na09f7670;
    wire        na2aff1a2;
    wire        ndd9fd3a9;
    wire [31:0] n6f0d9d89;
    wire [31:0] na06ee127;
    wire [31:0] nde71e8aa;
    wire [31:0] n7f6fad6f;
    wire [ 4:0] n8ba0a2ed;
    wire [31:0] na4a7b7b5;
    wire [31:0] n5accd007;
    wire [31:0] n07a5090b;
    wire [31:0] alu_out_e;
    wire [31:0] n91f94392;
    wire [31:0] n904c2213;
    wire        nd2b142b3;
    wire        n3d5f27d9;
    wire        n7f53869f;
    wire        n98ba4c39;
    wire [ 4:0] n6b1fbcba;
    wire        n43662c0a;
    wire [ 4:0] nbf4fc623;
    wire [ 4:0] ncf663439;
    wire        nde2f6c43;
    wire [31:0] n32bdf422;
    wire [31:0] n3ed6183e;
    wire [31:0] n49892969;
    wire        nb2caf28e;
    wire        n3fa34b46;
    wire        n1eb2b2fa;
    wire        n056046d3;
    wire        n9703c8b1;
    wire [ 4:0] n52b8365e;
    wire [ 4:0] n4edd4a4e;
    wire [ 4:0] n2e543fee;

    wire [31:0] pc_m;
    wire [31:0] n6167a0d6;
    wire        valid_m;
    wire [ 4:0] nec15d27b;
    wire [ 4:0] n5b450cbf;
    wire [ 4:0] n3fccf331;
    wire [31:0] n916d5fa2;
    wire [31:0] n0802aaff;
    wire [31:0] n3d1b40dd;
    wire [31:0] rd2_m_fwd;
    wire [31:0] n121d968c;
    wire [ 3:0] n57718a6a;
    wire [ 3:0] nb2efa750;
    wire [ 1:0] n9d0e7b70;
    wire [ 1:0] n9de069b8;
    wire        nc21bccee;
    wire        nc3d59822;
    wire [31:0] n88d5f4c3;
    wire [31:0] nad61e8a7;
    wire [31:0] n31c76d9f;
    wire [31:0] n4a0289d0;
    wire [ 4:0] n9499db09;
    wire [31:0] n38c3c28b;
    wire [31:0] nbdebc55a;
    wire        ndb810f4f;
    wire [ 3:0] nce784911;
    wire        nb67f7540;
    wire        naaff3b19;
    wire [31:0] dm_addr_m;
    wire [31:0] ned05c42b;
    wire [ 3:0] n2c02efa5;
    wire [ 3:0] n8d4dd041;
    wire [31:0] dm_rdata_m_raw;
    wire [31:0] ne4fe0bc8;
    wire        ne521c700;
    wire [ 4:0] nf1d50be7;
    wire [31:0] nf949c00b;
    wire        ndca41fe4;
    wire [ 4:0] ndf558811;
    wire [31:0] nfb6889fa;
    wire [ 4:0] n4d5f9c09;
    wire        n8268124d;
    wire [31:0] n9ea54456;
    wire [31:0] n346d0e50;
    wire [31:0] n2c44879f;
    wire        n11d169fb;
    wire        nbbf2ae36;
    wire [31:0] n7c052b65;
    wire        n833d7db0;
    wire        nc4f08738;
    wire        n9a546ec0;
    wire [31:0] n1de9bc5f;
    wire [31:0] nbc803478;
    wire        n9d8db3fc;
    wire        n81c653af;
    wire        na8e7e7a2;
    wire        nf923c223;
    wire [ 4:0] nb07c0a9f;
    wire [ 4:0] n37c37a77;
    wire [ 4:0] nc3900ca0;

    wire [31:0] pc_w;
    wire [31:0] n06d454fa;
    wire        valid_w;
    wire [ 4:0] ned958907;
    wire [ 4:0] n6fb28316;
    wire [ 4:0] n5a55e196;
    wire [31:0] n7d210ed8;
    wire [31:0] n00cd9cf1;
    wire [31:0] n5ff573ad;
    wire [31:0] ne3782c6c;
    wire [ 3:0] ne16c64ac;
    wire [ 3:0] n6ebf5bfd;
    wire        n897f0636;
    wire        n11981a78;
    wire [31:0] nfb98488f;
    wire [31:0] n697a1c41;
    wire [31:0] n528dace4;
    wire [31:0] n4062bbd5;
    wire [ 4:0] n589907bb;
    wire [31:0] n69cb209f;
    wire        n77d57a7c;
    wire [ 4:0] n2b54e9bc;
    wire [31:0] n1a0071ae;
    wire        grf_we_w;
    wire [ 4:0] grf_addr_w;
    wire [31:0] grf_wdata_w;

    wire        nd90b3910;
    wire        n2659bd03;
    wire        nfc65c256;
    wire        n6d84aa8c;
    wire        n49c231ab;
    wire [ 4:0] n0bebab03;
    wire [ 5:0] n33832c30;
    wire [31:0] nbd782a0d;
    wire [31:0] n29b3950c;
    wire        naab4e9e7;
    wire [31:0] ndc96d1d6;
    wire [31:0] nb3492c1c;
    wire [31:0] n57265414;
    wire [31:0] n168bb0be;
    wire [31:0] n88010d4d, nfbfbf42a, n898130e0;
    wire [31:0] n58f835e1, n47c5a6fb, n94f2d89e;
    wire [31:0] n02760f36;
    wire [31:0] n79752305;
    wire [31:0] n0839befa;
    wire [31:0] n986f28e5, nab3bbcdd, na2eb6409;
    wire [31:0] n0927d660, n767ef48b, n9f8633be;
    wire        n156059fd;
    wire        nb36c9c43;
    wire        n9cfb97df;
    wire        n7f88c5cf;
    wire        nb7f92546;
    wire        n4f7a263f;
    wire        n15443d51;
    wire        n654c7b33, n04cdab88;
    wire        nc53e030e, n37749db8;
    wire        ndd4c6c9d;
    wire [ 4:0] n7bf0362e;
    wire [ 4:0] n4ab5edc0;
    wire [31:0] n34e88403;
    wire [31:0] n640a86b4;
    wire        n2756bd93;
    reg  [31:0] n7e8e28cc, n51a716cd, n6c4e6933, n73a17af7, n1d0bb700, nd841dcbd;
    wire [ 4:0] n4c79d38e, n3f9d6893, nb6407f91, ncfa420a2, nec3fa704, n214bc124;
    wire        n3ca907a1, n350b1a63, n7ae24217, na275bcd1, n59c95a8f, n3d7e04a1;
    wire [31:0] n52269c28, nb82f2b9f, nff770df0, n8f1eae92, nd94908ea, nf482c9ea;
    wire [31:0] n476f16b7, n271cb564, n892ea5bb, ne4ef1fad, nb960753a, nb1a501f5;
    wire        n9f790b1a, n72979120, n2c1f2d37, n6e275d8e, n445eb81d, n875a77d0;
    wire [31:0] nc199220e, n70fd5162, n81c2d86f, n86114411, n04fb85ce, n6be41ee3;
    wire [31:0] n8617cd8d, nf271b856, na41912a9, nf0dc09f0, n3cb8e08c, n5ca2e90c;
    wire        n124de0c9;
    wire [31:0] na383265f;

    wire stall;
    wire n71118723, n06fa7643, n0d05d797, n795a16a0, n40664067, n280b5246;
    wire n34291b8e;
    wire ne98c57b7;
    wire nca93cb37;

    assign n32bdf422 = (32'h1 << nbf4fc623) | (32'h1 << ncf663439) | {32{nde2f6c43}};
    assign n9ea54456 = (32'h1 << ndf558811) | (32'h1 << n4d5f9c09) | {32{n8268124d}};
    assign n49892969 = n32bdf422 | n3ed6183e;
    assign n2c44879f = n9ea54456 | n346d0e50;
    assign n71118723 = n43662c0a && nbc5be4a5 != 0 && na09f7670 > nc622cfcd && n49892969[nbc5be4a5];
    assign n06fa7643 = n43662c0a && n8b5d4e06 != 0 && na09f7670 > n3e679472 && n49892969[n8b5d4e06];
    assign n0d05d797 = n43662c0a && n5ab449db != 0 && na09f7670 > n6a8c7426 && n49892969[n5ab449db];
    assign n795a16a0 = ndca41fe4 && nbc5be4a5 != 0 && n9de069b8 > nc622cfcd && n2c44879f[nbc5be4a5];
    assign n40664067 = ndca41fe4 && n8b5d4e06 != 0 && n9de069b8 > n3e679472 && n2c44879f[n8b5d4e06];
    assign n280b5246 = ndca41fe4 && n5ab449db != 0 && n9de069b8 > n6a8c7426 && n2c44879f[n5ab449db];

    assign n34291b8e  = nc3e0f8f4 && (n3d5f27d9 || nd2b142b3);
    assign n7f53869f       = valid_e && n6abf30d2[31:26] == `na9cf55f3 && (n6abf30d2[5:0] == `n340db49b || n6abf30d2[5:0] == `ne4d4d586);

    assign ne98c57b7 = nc1b5a36a && ((nb2caf28e && valid_e) || (n833d7db0 && valid_m));
    assign stall = n71118723 || n06fa7643 || n0d05d797 || n795a16a0 || n40664067 || n280b5246 || n34291b8e || ne98c57b7 || nca93cb37;

    assign i_inst_addr   = n41d600b0;
    assign nf39ba98f       = na9232ff2 ? 32'h0 : i_inst_rdata;
    assign m_data_addr   = dm_addr_m;
    assign m_data_byteen = n9d8db3fc ? 4'h0 : n8d4dd041;
    assign m_inst_addr   = pc_m;
    assign w_grf_we      = grf_we_w;
    assign w_grf_addr    = grf_addr_w;
    assign w_grf_wdata   = grf_wdata_w;
    assign w_inst_addr   = pc_w;
    assign macroscopic_pc = pc_m;

    assign nba1ea995 = (ndd4c6c9d)                         ? nbc803478
                   : (n2fbb1fe2 == `nef25a107 && ne1687bfe) ? nb926ddcf
                   : (n2fbb1fe2 == `ne9c2fc4d)                 ? rd1_d_fwd
                   : (n2fbb1fe2 == `nc8192842)                ? ncee38340
                   :                                         n41d600b0 + 4;
    assign n4a7c0772 = ~(n1b30d426 || ndd4c6c9d);
    assign na9232ff2   = n41d600b0[1:0] != 0 || n41d600b0 < 32'b11000000000000 || n41d600b0 > 32'b110111111111100;
    assign n2c3751b3 = na9232ff2 ? `nff80395d : `n43388dbf;
    assign nb49d8532       = n03331e61;

    nad0e7617 n57fe6dfe (
        .clk  (clk),
        .reset(reset),
        .n56af16b8   (~stall || n9d8db3fc),
        .n5cd5ebc9  (n9d8db3fc ? n02760f36 : n5cd5ebc9),
        .n41d600b0 (n41d600b0)
    );

    n699534a6 nce565d9d (
        .clk       (clk),
        .reset     (reset),
        .nda53e9ed     (n9d8db3fc),
        .n56af16b8        (~stall),
        .n41d600b0      (n4a7c0772 ? n41d600b0 : n5cd5ebc9),
        .nf39ba98f   (nf39ba98f),
        .n4a7c0772   (n4a7c0772),
        .n2c3751b3(n2c3751b3),
        .nb49d8532      (n4a7c0772 & nb49d8532),
        .pc_d      (pc_d),
        .n25d0323f   (n25d0323f),
        .valid_d   (valid_d),
        .n732aacb2(nb2299509),
        .nfd2914ce      (nfd2914ce)
    );

    assign nf8924a13       = n25d0323f[15:11];
    assign n77397023    = n25d0323f[15:0];
    assign n43a42f7a      = pc_d + 4;
    assign nb926ddcf = n43a42f7a + {{14{n77397023[15]}}, n77397023, 2'h0};
    assign ncee38340 = {n43a42f7a[31:28], n25d0323f[25:0], 2'h0};

    n550a208a nad3a6944 (
        .clk           (clk),
        .reset         (reset),
        .n25d0323f       (n25d0323f),
        .valid_d       (valid_d),
        .grf_we_w      (grf_we_w),
        .grf_addr_w    (grf_addr_w),
        .grf_wdata_w   (grf_wdata_w),
        .nbc5be4a5          (nbc5be4a5),
        .n8b5d4e06          (n8b5d4e06),
        .n475b6c67         (n475b6c67),
        .n2d81a697         (n2d81a697),
        .n5ab449db          (n5ab449db),
        .nf06234ec         (nf06234ec),
        .n2fbb1fe2      (n2fbb1fe2),
        .nac40730c      (nac40730c),
        .nc622cfcd     (nc622cfcd),
        .n3e679472     (n3e679472),
        .nc3e0f8f4     (nc3e0f8f4),
        .nf306af00       (nf306af00),
        .nc1b5a36a        (nc1b5a36a),
        .nb2299509 (nb2299509),
        .n5fe740d7(n5fe740d7)
    );

    assign rd1_d_fwd = (nbc5be4a5 == 0)                                    ? 32'h0
                     : (nbc5be4a5 == ndf558811 && ndca41fe4 && n9de069b8 == 0) ? nfb6889fa
                     : (nbc5be4a5 == grf_addr_w && grf_we_w)               ? grf_wdata_w
                     :                                                  n475b6c67;
    assign rd2_d_fwd = (n8b5d4e06 == 0)                                    ? 32'h0
                     : (n8b5d4e06 == ndf558811 && ndca41fe4 && n9de069b8 == 0) ? nfb6889fa
                     : (n8b5d4e06 == grf_addr_w && grf_we_w)               ? grf_wdata_w
                     :                                                  n2d81a697;
    assign n2de45282 = (n5ab449db == 0)                                    ? 32'h0
                     : (n5ab449db == ndf558811 && ndca41fe4 && n9de069b8 == 0) ? nfb6889fa
                     : (n5ab449db == grf_addr_w && grf_we_w)               ? grf_wdata_w
                     :                                                  nf06234ec;

    ne50cbcf4 nc7a73449 (
        .n8d136a39   (rd1_d_fwd),
        .nbab5f49f   (rd2_d_fwd),
        .n9f5e0262  (nac40730c),
        .n6a4d17f5(nc7914627)
    );

    nb15f40bd n3011f036 (
        .clk       (clk),
        .reset     (reset),
        .nda53e9ed     (n9d8db3fc),
        .nfdf6c0de    (stall),
        .n56af16b8        (1'h1),
        .pc_d      (pc_d),
        .n25d0323f   (n25d0323f),
        .valid_d   (valid_d),
        .n475b6c67     (rd1_d_fwd),
        .n2d81a697     (rd2_d_fwd),
        .n314fb874    (n314fb874),
        .nc501f0a8     (nc501f0a8),
        .n7b74ab94    (n7b74ab94),
        .n5ab449db      (n5ab449db),
        .nf06234ec     (n2de45282),
        .n732aacb2(n732aacb2),
        .nfd2914ce      (nfd2914ce),
        .pc_e      (pc_e),
        .n6abf30d2   (n6abf30d2),
        .valid_e   (valid_e),
        .n3c627373     (n3c627373),
        .nd8f32d0b     (nd8f32d0b),
        .ndd9fd3a9    (na2aff1a2),
        .n8ba0a2ed      (n8ba0a2ed),
        .na4a7b7b5     (na4a7b7b5),
        .na06ee127     (n6f0d9d89),
        .n7f6fad6f    (nde71e8aa),
        .n2e543fee(n52b8365e),
        .n9703c8b1      (n9703c8b1)
    );

    assign n6653c22d = n6abf30d2[25:21];
    assign n166e3e8c = n6abf30d2[20:16];
    assign nc95b499a = n6abf30d2[15:11];

    n049ab2ff n72daaeab (
        .n2e908232 (n6abf30d2),
        .n77a3b941  (na09f7670),
        .n15c5e2c7(nb2caf28e),
        .na23a4d0c(n4f7a263f),
        .nc8e83c2d  (n15443d51),
        .n335aaba7 (n4d9ad01f)
    );
    assign n7e8c2c67 = valid_e ? n4d9ad01f : 4'b0;

    assign rd1_e_fwd = (n6653c22d == 0)                                    ? 32'h0
                     : (n6653c22d == ndf558811 && ndca41fe4 && n9de069b8 == 0) ? nfb6889fa
                     : (n6653c22d == grf_addr_w && grf_we_w)               ? grf_wdata_w
                     :                                                  n3c627373;
    assign rd2_e_fwd = (n166e3e8c == 0)                                    ? 32'h0
                     : (n166e3e8c == ndf558811 && ndca41fe4 && n9de069b8 == 0) ? nfb6889fa
                     : (n166e3e8c == grf_addr_w && grf_we_w)               ? grf_wdata_w
                     :                                                  nd8f32d0b;
    assign n5accd007 = (n8ba0a2ed == 0)                                    ? 32'h0
                     : (n8ba0a2ed == ndf558811 && ndca41fe4 && n9de069b8 == 0) ? nfb6889fa
                     : (n8ba0a2ed == grf_addr_w && grf_we_w)               ? grf_wdata_w
                     :                                                  na4a7b7b5;

    nb069b4e3 n5fd7e099 (
        .clk        (clk),
        .reset      (reset),
        .n6abf30d2    (n6abf30d2),
        .valid_e    (valid_e && !n9d8db3fc),
        .nbc8ac99e     (n2756bd93),
        .n3c627373      (rd1_e_fwd),
        .nd8f32d0b      (rd2_e_fwd),
        .alu_out_e  (n07a5090b),
        .n91f94392       (n91f94392),
        .n904c2213       (n904c2213),
        .nd2b142b3(nd2b142b3),
        .n3d5f27d9   (n3d5f27d9),
        .n3fa34b46       (n3fa34b46),
        .n1eb2b2fa     (n1eb2b2fa),
        .n056046d3     (n056046d3)
    );

    assign n4edd4a4e = (!valid_e)            ? `n43388dbf
                          : (n52b8365e != 0)  ? n52b8365e
                          : (n3fa34b46)                ? `n0b75d226
                          : (n1eb2b2fa)              ? `nff80395d
                          : (n056046d3)              ? `n9c078ce5
                          :                         `n43388dbf;

    ncdc209d7 n80ecdfb3 (
        .n5bfff5ec    (valid_e),
        .n2e908232    (n6abf30d2),
        .n39bb8a73       (pc_e),
        .n3fe2aa28      (32'h0),
        .n91915401      (32'h0),
        .n87ae0e8b  (32'h0),
        .n3a65072b (32'h0),
        .nda7325f4      (32'h0),
        .nf34887fe   (n98ba4c39),
        .n1050919f (n6b1fbcba),
        .nab546a0b()
    );

    nacc50fbe n9b699068 (
        .clk       (clk),
        .reset     (reset),
        .nda53e9ed     (n9d8db3fc),
        .n56af16b8        (1'h1),
        .pc_e      (pc_e),
        .n6abf30d2   (n6abf30d2),
        .valid_e   (valid_e),
        .alu_out_e (alu_out_e),
        .n3c627373     (rd1_e_fwd),
        .nd8f32d0b     (rd2_e_fwd),
        .ndd9fd3a9    (ndd9fd3a9),
        .na06ee127     (na06ee127),
        .n7f6fad6f    (n7f6fad6f),
        .n8ba0a2ed      (n8ba0a2ed),
        .na4a7b7b5     (n5accd007),
        .n2e543fee(n2e543fee),
        .n9703c8b1      (n9703c8b1),
        .pc_m      (pc_m),
        .n6167a0d6   (n6167a0d6),
        .valid_m   (valid_m),
        .n121d968c (n121d968c),
        .n916d5fa2     (n916d5fa2),
        .n0802aaff     (n0802aaff),
        .nc3d59822    (nc21bccee),
        .n9499db09      (n9499db09),
        .n38c3c28b     (n38c3c28b),
        .nad61e8a7     (n88d5f4c3),
        .n4a0289d0    (n31c76d9f),
        .nc3900ca0(nb07c0a9f),
        .nf923c223      (nf923c223)
    );

    assign nec15d27b = n6167a0d6[25:21];
    assign n5b450cbf = n6167a0d6[20:16];
    assign n3fccf331 = n6167a0d6[15:11];

    n049ab2ff nedfcae3a (
        .n2e908232 (n6167a0d6),
        .n77a3b941  (n9d0e7b70),
        .ne4d3bcce (ndb810f4f),
        .nc6078ac6 (nce784911),
        .na7cd0917  (n11d169fb),
        .n7fae989b (nbbf2ae36),
        .n15c5e2c7(n833d7db0),
        .na23a4d0c(nc4f08738),
        .nc8e83c2d  (n9a546ec0),
        .n335aaba7 (n57718a6a)
    );
    assign nb2efa750     = valid_m ? n57718a6a : 4'b0;
    assign n9de069b8      = (n9d0e7b70 == 0) ? 2'b0 : n9d0e7b70 - 2'b1;
    assign nb67f7540 = valid_m & ndb810f4f;

    assign n3d1b40dd = (nec15d27b == 0)                      ? 32'h0
                     : (nec15d27b == grf_addr_w && grf_we_w) ? grf_wdata_w
                     :                                    n916d5fa2;
    assign rd2_m_fwd = (n5b450cbf == 0)                      ? 32'h0
                     : (n5b450cbf == grf_addr_w && grf_we_w) ? grf_wdata_w
                     :                                    n0802aaff;
    assign nbdebc55a = (n9499db09 == 0)                      ? 32'h0
                     : (n9499db09 == grf_addr_w && grf_we_w) ? grf_wdata_w
                     :                                    n38c3c28b;

    n6b060582 n78de947d (
        .n84d712ed     (dm_addr_m),
        .nc6078ac6    (nce784911),
        .n4221d5c8       (naaff3b19),
        .n8d8211b7    (ned05c42b),
        .n22439553 (m_data_rdata),
        .na7cd0917     (n11d169fb),
        .n7fae989b    (nbbf2ae36),
        .ne6edb3e7   (n2c02efa5),
        .nadeac87d(m_data_wdata),
        .n7fddba30    (n7c052b65),
        .n7b7c075b     (n81c653af),
        .n0c2f9eed     (na8e7e7a2)
    );

    assign n37c37a77 = (!valid_m)            ? `n43388dbf
                          : (nb07c0a9f != 0)  ? nb07c0a9f
                          : (n81c653af)              ? `nff80395d
                          : (na8e7e7a2)              ? `n9c078ce5
                          :                         `n43388dbf;

    assign n2659bd03 = n79752305[0] && !n79752305[1] && ((n79752305[15:10] & n33832c30) != 0);
    assign n9d8db3fc         = nfc65c256 || n6d84aa8c;
    assign n168bb0be    = {n0839befa[31:16], n33832c30, n0839befa[9:0]};
    assign n88010d4d    = (n4ab5edc0 == 5'b1100) ? ((rd2_m_fwd & ndc96d1d6) | (n79752305 & ~ndc96d1d6))
                   : (n9a546ec0 && valid_m)   ? n158fe25a(n79752305)
                   :                         n79752305;
    assign nfbfbf42a = (n4ab5edc0 == 5'b1101) ? ((rd2_m_fwd & nb3492c1c) | (n168bb0be & ~nb3492c1c))
                   :                         n168bb0be;
    assign n898130e0   = (n4ab5edc0 == 5'b1110) ? ((rd2_m_fwd & n57265414) | (nbc803478 & ~n57265414))
                   :                         nbc803478;
    assign n58f835e1    = n9d8db3fc ? nbd782a0d : n88010d4d;
    assign n47c5a6fb = n9d8db3fc ? {naab4e9e7, n168bb0be[30:7], n0bebab03, n168bb0be[1:0]} : nfbfbf42a;
    assign n94f2d89e   = n9d8db3fc ? n29b3950c : n898130e0;

    naea6f287 n700bbe52 (
        .clk       (clk),
        .reset     (reset),
        .n84d712ed      (n3fccf331),
        .n58f835e1    (n58f835e1),
        .n47c5a6fb (n47c5a6fb),
        .n94f2d89e   (n94f2d89e),
        .n7fddba30     (n1de9bc5f),
        .n50a9ad71    (n79752305),
        .ncbbedf86 (n0839befa),
        .nbc803478       (nbc803478)
    );
    assign dm_rdata_m_raw = (nc4f08738 && n124de0c9) ? na383265f
                          : (nc4f08738)             ? n1de9bc5f
                          :                          n7c052b65;

    assign nd90b3910   = valid_m && !n9d8db3fc;
    assign n7bf0362e = (valid_e && nb2caf28e) ? nc95b499a : 5'b0;
    assign n4ab5edc0 = (valid_m && n833d7db0) ? n3fccf331 : 5'b0;
    assign n49c231ab    = n9d8db3fc && !nfc65c256;
    assign n156059fd        = n79752305[1];
    assign nb36c9c43      = n156059fd;

    assign n986f28e5       = n88010d4d;
    assign nab3bbcdd    = nfbfbf42a;
    assign na2eb6409      = n898130e0;

    assign n0927d660       = nb7f92546 ? n158fe25a(n986f28e5) : n986f28e5;
    assign n767ef48b    = nab3bbcdd;
    assign n9f8633be      = na2eb6409;
    assign n9cfb97df      = n986f28e5[1];
    assign n7f88c5cf      = n0927d660[1];
    assign nb7f92546     = valid_e && n15443d51;
    assign n654c7b33     = valid_e && n4f7a263f;
    assign n04cdab88     = valid_e && nb2caf28e;
    assign nc53e030e     = valid_m && nc4f08738;
    assign n37749db8     = valid_m && n833d7db0;
    assign n34e88403   = dm_addr_m;
    assign n640a86b4   = (nce784911 == `n939b05a9) ? dm_addr_m
                      : (nce784911 == `n1b3f7919) ? dm_addr_m + 32'b1
                      :                         dm_addr_m + 32'b11;

    assign n9f790b1a = nd90b3910 && n833d7db0 && n4c79d38e != 0 && n3fccf331 == n4c79d38e;
    assign n72979120 = nd90b3910 && n833d7db0 && n3f9d6893 != 0 && n3fccf331 == n3f9d6893;
    assign n2c1f2d37 = nd90b3910 && n833d7db0 && nb6407f91 != 0 && n3fccf331 == nb6407f91;
    assign n6e275d8e = nd90b3910 && n833d7db0 && ncfa420a2 != 0 && n3fccf331 == ncfa420a2;
    assign n445eb81d = nd90b3910 && n833d7db0 && nec3fa704 != 0 && n3fccf331 == nec3fa704;
    assign n875a77d0 = nd90b3910 && n833d7db0 && n214bc124 != 0 && n3fccf331 == n214bc124;

    always @(posedge clk) begin
        if (reset) begin
            n7e8e28cc <= n476f16b7;
            n51a716cd <= n271cb564;
            n6c4e6933 <= n892ea5bb;
            n73a17af7 <= ne4ef1fad;
            n1d0bb700 <= nb960753a;
            nd841dcbd <= nb1a501f5;
        end else begin
            if (n3ca907a1) n7e8e28cc <= n52269c28;
            if (n350b1a63) n51a716cd <= nb82f2b9f;
            if (n7ae24217) n6c4e6933 <= nff770df0;
            if (na275bcd1) n73a17af7 <= n8f1eae92;
            if (n59c95a8f) n1d0bb700 <= nd94908ea;
            if (n3d7e04a1) nd841dcbd <= nf482c9ea;
        end
    end

    assign nc199220e = n3ca907a1 ? n52269c28 : n7e8e28cc;
    assign n70fd5162 = n350b1a63 ? nb82f2b9f : n51a716cd;
    assign n81c2d86f = n7ae24217 ? nff770df0 : n6c4e6933;
    assign n86114411 = na275bcd1 ? n8f1eae92 : n73a17af7;
    assign n04fb85ce = n59c95a8f ? nd94908ea : n1d0bb700;
    assign n6be41ee3 = n3d7e04a1 ? nf482c9ea : nd841dcbd;

    assign n8617cd8d = nc199220e;
    assign nf271b856 = n70fd5162;
    assign na41912a9 = n81c2d86f;
    assign nf0dc09f0 = n86114411;
    assign n3cb8e08c = n04fb85ce;
    assign n5ca2e90c = n6be41ee3;

    assign n124de0c9   = n3fccf331 != 0 && (n3fccf331 == n4c79d38e || n3fccf331 == n3f9d6893 || n3fccf331 == nb6407f91
                                   || n3fccf331 == ncfa420a2 || n3fccf331 == nec3fa704 || n3fccf331 == n214bc124);
    assign na383265f = (n3fccf331 == n4c79d38e) ? n7e8e28cc
                      : (n3fccf331 == n3f9d6893) ? n51a716cd
                      : (n3fccf331 == nb6407f91) ? n6c4e6933
                      : (n3fccf331 == ncfa420a2) ? n73a17af7
                      : (n3fccf331 == nec3fa704) ? n1d0bb700
                      :                     nd841dcbd;

    ncdc209d7 n946958f2 (
        .n5bfff5ec    (valid_m),
        .n2e908232    (n6167a0d6),
        .n39bb8a73       (pc_m),
        .n3fe2aa28      (n3d1b40dd),
        .n91915401      (rd2_m_fwd),
        .n87ae0e8b  (n121d968c),
        .n3a65072b (32'h0),
        .nda7325f4      (nad61e8a7),
        .nf34887fe   (ne521c700),
        .n1050919f (nf1d50be7),
        .nab546a0b(nf949c00b)
    );

    nfa2efba5 n4d19f722 (
        .clk       (clk),
        .reset     (reset),
        .nda53e9ed     (n9d8db3fc),
        .n56af16b8        (1'h1),
        .pc_m      (pc_m),
        .n6167a0d6   (n6167a0d6),
        .valid_m   (valid_m),
        .n121d968c (n121d968c),
        .ne4fe0bc8(ne4fe0bc8),
        .n916d5fa2     (n3d1b40dd),
        .n0802aaff     (rd2_m_fwd),
        .nc3d59822    (nc3d59822),
        .nad61e8a7     (nad61e8a7),
        .n4a0289d0    (n4a0289d0),
        .n9499db09      (n9499db09),
        .n38c3c28b     (nbdebc55a),
        .pc_w      (pc_w),
        .n06d454fa   (n06d454fa),
        .valid_w   (valid_w),
        .n5ff573ad (n5ff573ad),
        .ne3782c6c(ne3782c6c),
        .n7d210ed8     (n7d210ed8),
        .n00cd9cf1     (n00cd9cf1),
        .n11981a78    (n897f0636),
        .n589907bb      (n589907bb),
        .n69cb209f     (n69cb209f),
        .n697a1c41     (nfb98488f),
        .n4062bbd5    (n528dace4)
    );

    assign ned958907 = n06d454fa[25:21];
    assign n6fb28316 = n06d454fa[20:16];
    assign n5a55e196 = n06d454fa[15:11];

    n049ab2ff n794bcefe (
        .n2e908232(n06d454fa),
        .n335aaba7(ne16c64ac)
    );
    assign n6ebf5bfd = valid_w ? ne16c64ac : 4'b0;

    ncdc209d7 nc26ba342 (
        .n5bfff5ec    (valid_w),
        .n2e908232    (n06d454fa),
        .n39bb8a73       (pc_w),
        .n3fe2aa28      (n7d210ed8),
        .n91915401      (n00cd9cf1),
        .n87ae0e8b  (n5ff573ad),
        .n3a65072b (ne3782c6c),
        .nda7325f4      (n697a1c41),
        .nf34887fe   (n77d57a7c),
        .n1050919f (n2b54e9bc),
        .nab546a0b(n1a0071ae)
    );

    assign ne1687bfe    = nc7914627;
    assign n1b30d426   = 1'h0;
    assign n5cd5ebc9         = nba1ea995;
    assign n314fb874      = 1'h0;
    assign nc501f0a8       = 32'h0;
    assign n7b74ab94      = 32'h0;
    assign nca93cb37 = 1'h0;
    assign n5ab449db        = 5'b0;
    assign n6a8c7426   = `na72c843d;
    assign n732aacb2  = n5fe740d7;
    assign ndd4c6c9d = nc1b5a36a;

    assign ndd9fd3a9             = na2aff1a2;
    assign na06ee127              = n6f0d9d89;
    assign n7f6fad6f             = nde71e8aa;
    assign alu_out_e          = n07a5090b;
    assign n43662c0a           = n98ba4c39;
    assign nbf4fc623         = n6b1fbcba;
    assign ncf663439     = 5'b0;
    assign nde2f6c43 = 1'h0;
    assign n3ed6183e         = 32'h0;
    assign n2e543fee         = n4edd4a4e;
    assign n2756bd93           = (n2e543fee == `n43388dbf);

    assign nc3d59822             = nc21bccee;
    assign nad61e8a7              = n88d5f4c3;
    assign n4a0289d0             = n31c76d9f;
    assign dm_addr_m          = n121d968c;
    assign naaff3b19            = nb67f7540;
    assign ned05c42b         = rd2_m_fwd;
    assign n8d4dd041        = n2c02efa5;
    assign ne4fe0bc8         = dm_rdata_m_raw;
    assign ndca41fe4           = ne521c700;
    assign ndf558811         = nf1d50be7;
    assign nfb6889fa        = nf949c00b;
    assign n4d5f9c09     = 5'b0;
    assign n8268124d = 1'h0;
    assign n346d0e50         = 32'h0;
    assign nc3900ca0         = n37c37a77;

    assign n11981a78      = n897f0636;
    assign n697a1c41       = nfb98488f;
    assign n4062bbd5      = n528dace4;
    assign grf_we_w    = n77d57a7c;
    assign grf_addr_w  = n2b54e9bc;
    assign grf_wdata_w = n1a0071ae;

    assign n02760f36 = `n8f8122b3;

    assign n33832c30   = nff22a2cf;

    assign nfc65c256     = n2659bd03;

    assign n6d84aa8c    = !n79752305[1] && nc3900ca0 != `n43388dbf;

    assign nbd782a0d      = n79752305 | 32'b10;

    assign n29b3950c     = nf923c223 ? pc_m - 32'b100 : pc_m;

    assign naab4e9e7      = nf923c223;

    assign n0bebab03    = nfc65c256 ? `nc75447ab : nc3900ca0;

    assign ndc96d1d6    = 32'b1111110000000011;
    assign nb3492c1c = 32'b0;
    assign n57265414   = 32'b11111111111111111111111111111111;

    assign n03331e61      = n2fbb1fe2 != `n17cf8a11;

    assign n4c79d38e   = 5'b0;
    assign n3ca907a1    = n9f790b1a;
    assign n52269c28 = rd2_m_fwd;
    assign n476f16b7   = 32'h0;

    assign n3f9d6893   = 5'b0;
    assign n350b1a63    = n72979120;
    assign nb82f2b9f = rd2_m_fwd;
    assign n271cb564   = 32'h0;

    assign nb6407f91   = 5'b0;
    assign n7ae24217    = n2c1f2d37;
    assign nff770df0 = rd2_m_fwd;
    assign n892ea5bb   = 32'h0;

    assign ncfa420a2   = 5'b0;
    assign na275bcd1    = n6e275d8e;
    assign n8f1eae92 = rd2_m_fwd;
    assign ne4ef1fad   = 32'h0;

    assign nec3fa704   = 5'b0;
    assign n59c95a8f    = n445eb81d;
    assign nd94908ea = rd2_m_fwd;
    assign nb960753a   = 32'h0;

    assign n214bc124   = 5'b0;
    assign n3d7e04a1    = n875a77d0;
    assign nf482c9ea = rd2_m_fwd;
    assign nb1a501f5   = 32'h0;

    function [31:0] n158fe25a;
        input [31:0] s;
        begin
            n158fe25a = s & ~32'b10;
        end
    endfunction

    function [5:0] n279300ec;
        input [31:0] n5f49879c;
        integer n14867eb4;
        begin
            n279300ec = 6'b0;
            for (n14867eb4 = 0; n14867eb4 < 32; n14867eb4 = n14867eb4 + 1)
                n279300ec = n279300ec + n5f49879c[n14867eb4];
        end
    endfunction
endmodule
`default_nettype wire
