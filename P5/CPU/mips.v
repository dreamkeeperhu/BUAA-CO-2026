`default_nettype none
`include "fa8a50335.v"
module mips (
    input wire clk,
    input wire reset
);

    wire [31:0] na6bc8000;
    wire [31:0] ncf5c5ee9;
    wire        n23235156;
    wire [31:0] n539f516b;
    wire [31:0] nce8363a0;

    wire [31:0] pc_d;
    wire [31:0] n8a4863be;
    wire        valid_d;
    wire [ 4:0] nae023b22;
    wire [ 4:0] n149e90c9;
    wire [ 4:0] n853a4baf;
    wire [15:0] nafcf8dca;
    wire [31:0] nbe869dc8;
    wire [31:0] n8078c206;
    wire [31:0] rd1_d_fwd;
    wire [31:0] rd2_d_fwd;
    wire [ 3:0] n3f11e108;
    wire [ 3:0] ne3de1bef;
    wire [ 3:0] n39a8abb2;
    wire [ 1:0] n020703d5;
    wire [ 1:0] n22dc60dd;
    wire [31:0] n4a44044f;
    wire [31:0] n06dd27bf;
    wire [31:0] n54ab432b;
    wire        n5e9a08b7;
    wire        n0b6ff2ba;
    wire        n7690a187;
    wire        nb562a170;
    wire [31:0] n7282c0ec;
    wire [ 4:0] naa2f7ccd;
    wire [ 1:0] nb24c8115;
    wire [31:0] n822f97e5;
    wire [31:0] n9240baa4;

    wire [31:0] pc_e;
    wire [31:0] n04c44f49;
    wire        valid_e;
    wire [ 4:0] n2602b3c9;
    wire [ 4:0] n4aca6891;
    wire [ 4:0] nba7615f0;
    wire [31:0] nc6a8b675;
    wire [31:0] n6770e0d4;
    wire [31:0] rd1_e_fwd;
    wire [31:0] rd2_e_fwd;
    wire [ 3:0] na4407b6a;
    wire [ 3:0] ncd14b8e5;
    wire [ 1:0] ne7094943;
    wire        nfe6f1e1e;
    wire        nf94416b5;
    wire [31:0] n4186bd20;
    wire [31:0] nd73c0b16;
    wire [ 4:0] n955a2fdb;
    wire [31:0] n1427c405;
    wire [31:0] ne5bf2914;
    wire [31:0] n2ee59dc6;
    wire [31:0] alu_out_e;
    wire        n47e12d3a;
    wire [ 4:0] n5424e81f;
    wire        n0fa6bcb1;
    wire [ 4:0] n61dd09d3;
    wire [ 4:0] n971ec7b4;
    wire        n9c08b879;
    wire [31:0] n1e5f2b38;
    wire [31:0] n1c1b66cb;
    wire [31:0] n367b386d;

    wire [31:0] pc_m;
    wire [31:0] n0073e79b;
    wire        valid_m;
    wire [ 4:0] nfd92d9ed;
    wire [ 4:0] n72f2abb7;
    wire [ 4:0] nbd7df1cc;
    wire [31:0] n923ff1a9;
    wire [31:0] nfb00e780;
    wire [31:0] n634d0dd9;
    wire [31:0] rd2_m_fwd;
    wire [31:0] n10c52b2b;
    wire [ 3:0] n8b4f1a26;
    wire [ 3:0] n0106abcc;
    wire [ 1:0] n7fe89751;
    wire [ 1:0] nbff04df6;
    wire        n5a520827;
    wire        n70d40863;
    wire [31:0] nc7daee4c;
    wire [31:0] nd64cf243;
    wire [ 4:0] nce8f1cb8;
    wire [31:0] n0244d960;
    wire [31:0] nf5356225;
    wire        ne0f68b66;
    wire        nb862349d;
    wire        nb2791a31;
    wire [31:0] dm_addr_m;
    wire [31:0] nfc6ff2c2;
    wire [31:0] dm_rdata_m_raw;
    wire [31:0] n707eb350;
    wire        n641945e9;
    wire [ 4:0] nf9320d26;
    wire [31:0] nc18cd488;
    wire        n08f151d8;
    wire [ 4:0] n00c5f2be;
    wire [31:0] nf720d117;
    wire [ 4:0] n89d435de;
    wire        n10d8aa99;
    wire [31:0] n64449263;
    wire [31:0] nfd66b130;
    wire [31:0] n26312e7a;

    wire [31:0] pc_w;
    wire [31:0] n728ace03;
    wire        valid_w;
    wire [ 4:0] n6b868f17;
    wire [ 4:0] ncd30c086;
    wire [ 4:0] n26765e84;
    wire [31:0] n65d6c899;
    wire [31:0] n87c2a56a;
    wire [31:0] nd49eefc5;
    wire [31:0] na18fb598;
    wire [ 3:0] nd953e1f3;
    wire [ 3:0] n94269cde;
    wire        n751afc34;
    wire        nd3487604;
    wire [31:0] n90e9f9dd;
    wire [31:0] nf43b1d18;
    wire [ 4:0] na4759719;
    wire [31:0] nb9b0366a;
    wire        ndadcb4ba;
    wire [ 4:0] nbb56d0c1;
    wire [31:0] n42025b99;
    wire        grf_we_w;
    wire [ 4:0] grf_addr_w;
    wire [31:0] grf_wdata_w;

    wire stall;
    wire n20aba827, n71ff820b, n91048242, nf0b26f84, na701aad4, n25172a52;
    wire n009bd617;

    assign n1e5f2b38 = (32'h1 << n61dd09d3) | (32'h1 << n971ec7b4) | {32{n9c08b879}};
    assign n64449263 = (32'h1 << n00c5f2be) | (32'h1 << n89d435de) | {32{n10d8aa99}};
    assign n367b386d = n1e5f2b38 | n1c1b66cb;
    assign n26312e7a = n64449263 | nfd66b130;
    assign n20aba827 = n0fa6bcb1 && nae023b22 != 0 && ne7094943 > n020703d5 && n367b386d[nae023b22];
    assign n71ff820b = n0fa6bcb1 && n149e90c9 != 0 && ne7094943 > n22dc60dd && n367b386d[n149e90c9];
    assign n91048242 = n0fa6bcb1 && naa2f7ccd != 0 && ne7094943 > nb24c8115 && n367b386d[naa2f7ccd];
    assign nf0b26f84 = n08f151d8 && nae023b22 != 0 && nbff04df6 > n020703d5 && n26312e7a[nae023b22];
    assign na701aad4 = n08f151d8 && n149e90c9 != 0 && nbff04df6 > n22dc60dd && n26312e7a[n149e90c9];
    assign n25172a52 = n08f151d8 && naa2f7ccd != 0 && nbff04df6 > nb24c8115 && n26312e7a[naa2f7ccd];
    assign stall = n20aba827 || n71ff820b || n91048242 || nf0b26f84 || na701aad4 || n25172a52 || n009bd617;

    assign n539f516b = (ne3de1bef == `nc4eb35bc && n0b6ff2ba) ? n06dd27bf
                   : (ne3de1bef == `n4a7a5956)                 ? rd1_d_fwd
                   : (ne3de1bef == `ne10e21e7)                ? n54ab432b
                   :                                         na6bc8000 + 4;
    assign n23235156 = ~n7690a187;

    ne4e43c68 n94846319 (
        .clk  (clk),
        .reset(reset),
        .n59d99b0b   (~stall),
        .nce8363a0    (nce8363a0),
        .na6bc8000   (na6bc8000),
        .ncf5c5ee9(ncf5c5ee9)
    );

    n9dc61d8d n2e4d1ab4 (
        .clk    (clk),
        .reset  (reset),
        .n776476bb  (1'h0),
        .n59d99b0b     (~stall),
        .na6bc8000   (na6bc8000),
        .ncf5c5ee9(ncf5c5ee9),
        .n23235156(n23235156),
        .pc_d   (pc_d),
        .n8a4863be(n8a4863be),
        .valid_d(valid_d)
    );

    assign n853a4baf       = n8a4863be[15:11];
    assign nafcf8dca    = n8a4863be[15:0];
    assign n4a44044f      = pc_d + 4;
    assign n06dd27bf = n4a44044f + {{14{nafcf8dca[15]}}, nafcf8dca, 2'h0};
    assign n54ab432b = {n4a44044f[31:28], n8a4863be[25:0], 2'h0};

    n25945b09 n8a942eba (
        .clk        (clk),
        .reset      (reset),
        .n8a4863be    (n8a4863be),
        .valid_d    (valid_d),
        .grf_we_w   (grf_we_w),
        .grf_addr_w (grf_addr_w),
        .grf_wdata_w(grf_wdata_w),
        .nae023b22       (nae023b22),
        .n149e90c9       (n149e90c9),
        .nbe869dc8      (nbe869dc8),
        .n8078c206      (n8078c206),
        .naa2f7ccd       (naa2f7ccd),
        .n822f97e5      (n822f97e5),
        .ne3de1bef   (ne3de1bef),
        .n39a8abb2   (n39a8abb2),
        .n020703d5  (n020703d5),
        .n22dc60dd  (n22dc60dd),
        .n3f11e108    (n3f11e108)
    );

    assign rd1_d_fwd = (nae023b22 == 0)                                    ? 32'h0
                     : (nae023b22 == n00c5f2be && n08f151d8 && nbff04df6 == 0) ? nf720d117
                     : (nae023b22 == grf_addr_w && grf_we_w)               ? grf_wdata_w
                     :                                                  nbe869dc8;
    assign rd2_d_fwd = (n149e90c9 == 0)                                    ? 32'h0
                     : (n149e90c9 == n00c5f2be && n08f151d8 && nbff04df6 == 0) ? nf720d117
                     : (n149e90c9 == grf_addr_w && grf_we_w)               ? grf_wdata_w
                     :                                                  n8078c206;
    assign n9240baa4 = (naa2f7ccd == 0)                                    ? 32'h0
                     : (naa2f7ccd == n00c5f2be && n08f151d8 && nbff04df6 == 0) ? nf720d117
                     : (naa2f7ccd == grf_addr_w && grf_we_w)               ? grf_wdata_w
                     :                                                  n822f97e5;

    nb8c75360 n6afaa154 (
        .nb525722d   (rd1_d_fwd),
        .nac635424   (rd2_d_fwd),
        .naf955e53  (n39a8abb2),
        .ne0343b32(n5e9a08b7)
    );

    nca634f29 n46c2e7e1 (
        .clk    (clk),
        .reset  (reset),
        .n776476bb  (stall),
        .n59d99b0b     (1'h1),
        .pc_d   (pc_d),
        .n8a4863be(n8a4863be),
        .valid_d(valid_d),
        .nbe869dc8  (rd1_d_fwd),
        .n8078c206  (rd2_d_fwd),
        .nb562a170 (nb562a170),
        .n7282c0ec  (n7282c0ec),
        .naa2f7ccd   (naa2f7ccd),
        .n822f97e5  (n9240baa4),
        .pc_e   (pc_e),
        .n04c44f49(n04c44f49),
        .valid_e(valid_e),
        .nc6a8b675  (nc6a8b675),
        .n6770e0d4  (n6770e0d4),
        .nf94416b5 (nfe6f1e1e),
        .n955a2fdb   (n955a2fdb),
        .n1427c405  (n1427c405),
        .nd73c0b16  (n4186bd20)
    );

    assign n2602b3c9 = n04c44f49[25:21];
    assign n4aca6891 = n04c44f49[20:16];
    assign nba7615f0 = n04c44f49[15:11];

    n61914dad nc4baed9c (
        .ne104a5f4 (n04c44f49),
        .n451e89df  (ne7094943),
        .nec6b6fd4 (na4407b6a)
    );
    assign ncd14b8e5 = valid_e ? na4407b6a : 4'b0;

    assign rd1_e_fwd = (n2602b3c9 == 0)                                    ? 32'h0
                     : (n2602b3c9 == n00c5f2be && n08f151d8 && nbff04df6 == 0) ? nf720d117
                     : (n2602b3c9 == grf_addr_w && grf_we_w)               ? grf_wdata_w
                     :                                                  nc6a8b675;
    assign rd2_e_fwd = (n4aca6891 == 0)                                    ? 32'h0
                     : (n4aca6891 == n00c5f2be && n08f151d8 && nbff04df6 == 0) ? nf720d117
                     : (n4aca6891 == grf_addr_w && grf_we_w)               ? grf_wdata_w
                     :                                                  n6770e0d4;
    assign ne5bf2914 = (n955a2fdb == 0)                                    ? 32'h0
                     : (n955a2fdb == n00c5f2be && n08f151d8 && nbff04df6 == 0) ? nf720d117
                     : (n955a2fdb == grf_addr_w && grf_we_w)               ? grf_wdata_w
                     :                                                  n1427c405;

    naf61fbd7 n1f9c0c0b (
        .n04c44f49    (n04c44f49),
        .nc6a8b675      (rd1_e_fwd),
        .n6770e0d4      (rd2_e_fwd),
        .alu_out_e  (n2ee59dc6)
    );

    nc3ce8df8 n7cc7aa59 (
        .n9a45e36e    (valid_e),
        .ne104a5f4    (n04c44f49),
        .n24851990       (pc_e),
        .n93752459      (32'h0),
        .n4ba2eb73      (32'h0),
        .n407c7bb7  (32'h0),
        .n71cff8c7 (32'h0),
        .n6271c382      (32'h0),
        .nb8891b01   (n47e12d3a),
        .ndd032bf6 (n5424e81f),
        .n14e66ea8()
    );

    na1be9b43 nad0af8e6 (
        .clk      (clk),
        .reset    (reset),
        .n776476bb    (1'h0),
        .n59d99b0b       (1'h1),
        .pc_e     (pc_e),
        .n04c44f49  (n04c44f49),
        .valid_e  (valid_e),
        .alu_out_e(alu_out_e),
        .nc6a8b675    (rd1_e_fwd),
        .n6770e0d4    (rd2_e_fwd),
        .nf94416b5   (nf94416b5),
        .nd73c0b16    (nd73c0b16),
        .n955a2fdb     (n955a2fdb),
        .n1427c405    (ne5bf2914),
        .pc_m     (pc_m),
        .n0073e79b  (n0073e79b),
        .valid_m  (valid_m),
        .n10c52b2b(n10c52b2b),
        .n923ff1a9    (n923ff1a9),
        .nfb00e780    (nfb00e780),
        .n70d40863   (n5a520827),
        .nce8f1cb8     (nce8f1cb8),
        .n0244d960    (n0244d960),
        .nd64cf243    (nc7daee4c)
    );

    assign nfd92d9ed = n0073e79b[25:21];
    assign n72f2abb7 = n0073e79b[20:16];
    assign nbd7df1cc = n0073e79b[15:11];

    n61914dad nee8d042f (
        .ne104a5f4 (n0073e79b),
        .n451e89df  (n7fe89751),
        .n564c1937 (ne0f68b66),
        .nec6b6fd4 (n8b4f1a26)
    );
    assign n0106abcc     = valid_m ? n8b4f1a26 : 4'b0;
    assign nbff04df6      = (n7fe89751 == 0) ? 2'b0 : n7fe89751 - 2'b1;
    assign nb862349d = valid_m & ne0f68b66;

    assign n634d0dd9 = (nfd92d9ed == 0)                      ? 32'h0
                     : (nfd92d9ed == grf_addr_w && grf_we_w) ? grf_wdata_w
                     :                                    n923ff1a9;
    assign rd2_m_fwd = (n72f2abb7 == 0)                      ? 32'h0
                     : (n72f2abb7 == grf_addr_w && grf_we_w) ? grf_wdata_w
                     :                                    nfb00e780;
    assign nf5356225 = (nce8f1cb8 == 0)                      ? 32'h0
                     : (nce8f1cb8 == grf_addr_w && grf_we_w) ? grf_wdata_w
                     :                                    n0244d960;

    n4640d0a3 n5592c3bc (
        .clk  (clk),
        .reset(reset),
        .n8de1ef6d (dm_addr_m),
        .n3db57cd2   (nb2791a31),
        .nfe5c5307(nfc6ff2c2),
        .n4bdccf6d(dm_rdata_m_raw)
    );

    nc3ce8df8 n00967f80 (
        .n9a45e36e    (valid_m),
        .ne104a5f4    (n0073e79b),
        .n24851990       (pc_m),
        .n93752459      (n634d0dd9),
        .n4ba2eb73      (rd2_m_fwd),
        .n407c7bb7  (n10c52b2b),
        .n71cff8c7 (32'h0),
        .n6271c382      (nd64cf243),
        .nb8891b01   (n641945e9),
        .ndd032bf6 (nf9320d26),
        .n14e66ea8(nc18cd488)
    );

    na9b28737 n0095f7d1 (
        .clk       (clk),
        .reset     (reset),
        .n776476bb     (1'h0),
        .n59d99b0b        (1'h1),
        .pc_m      (pc_m),
        .n0073e79b   (n0073e79b),
        .valid_m   (valid_m),
        .n10c52b2b (n10c52b2b),
        .n707eb350(n707eb350),
        .n923ff1a9     (n634d0dd9),
        .nfb00e780     (rd2_m_fwd),
        .n70d40863    (n70d40863),
        .nd64cf243     (nd64cf243),
        .nce8f1cb8      (nce8f1cb8),
        .n0244d960     (nf5356225),
        .pc_w      (pc_w),
        .n728ace03   (n728ace03),
        .valid_w   (valid_w),
        .nd49eefc5 (nd49eefc5),
        .na18fb598(na18fb598),
        .n65d6c899     (n65d6c899),
        .n87c2a56a     (n87c2a56a),
        .nd3487604    (n751afc34),
        .na4759719      (na4759719),
        .nb9b0366a     (nb9b0366a),
        .nf43b1d18     (n90e9f9dd)
    );

    assign n6b868f17 = n728ace03[25:21];
    assign ncd30c086 = n728ace03[20:16];
    assign n26765e84 = n728ace03[15:11];

    n61914dad n19311828 (
        .ne104a5f4 (n728ace03),
        .nec6b6fd4 (nd953e1f3)
    );
    assign n94269cde = valid_w ? nd953e1f3 : 4'b0;

    nc3ce8df8 n5bca269c (
        .n9a45e36e    (valid_w),
        .ne104a5f4    (n728ace03),
        .n24851990       (pc_w),
        .n93752459      (n65d6c899),
        .n4ba2eb73      (n87c2a56a),
        .n407c7bb7  (nd49eefc5),
        .n71cff8c7 (na18fb598),
        .n6271c382      (nf43b1d18),
        .nb8891b01   (ndadcb4ba),
        .ndd032bf6 (nbb56d0c1),
        .n14e66ea8(n42025b99)
    );

    assign n0b6ff2ba    = n5e9a08b7;
    assign n7690a187   = 1'h0;
    assign nce8363a0         = n539f516b;
    assign nb562a170      = 1'h0;
    assign n7282c0ec       = 32'h0;
    assign n009bd617 = 1'h0;
    assign naa2f7ccd        = 5'b0;
    assign nb24c8115   = `nbcaf8814;

    assign nf94416b5             = nfe6f1e1e;
    assign nd73c0b16              = n4186bd20;
    assign alu_out_e          = n2ee59dc6;
    assign n0fa6bcb1           = n47e12d3a;
    assign n61dd09d3         = n5424e81f;
    assign n971ec7b4     = 5'b0;
    assign n9c08b879 = 1'h0;
    assign n1c1b66cb         = 32'h0;

    assign n70d40863             = n5a520827;
    assign nd64cf243              = nc7daee4c;
    assign dm_addr_m          = n10c52b2b;
    assign nb2791a31            = nb862349d;
    assign nfc6ff2c2         = rd2_m_fwd;
    assign n707eb350         = dm_rdata_m_raw;
    assign n08f151d8           = n641945e9;
    assign n00c5f2be         = nf9320d26;
    assign nf720d117        = nc18cd488;
    assign n89d435de     = 5'b0;
    assign n10d8aa99 = 1'h0;
    assign nfd66b130         = 32'h0;

    assign nd3487604      = n751afc34;
    assign nf43b1d18       = n90e9f9dd;
    assign grf_we_w    = ndadcb4ba;
    assign grf_addr_w  = nbb56d0c1;
    assign grf_wdata_w = n42025b99;

    always @(posedge clk) begin
        if (!reset && grf_we_w && grf_addr_w != 0) begin
            $display("%d@%h: $%d <= %h", $time, pc_w, grf_addr_w, grf_wdata_w);
        end
        if (!reset && nb2791a31) begin
            $display("%d@%h: *%h <= %h", $time, pc_m, dm_addr_m, nfc6ff2c2);
        end
    end
endmodule
`default_nettype wire
