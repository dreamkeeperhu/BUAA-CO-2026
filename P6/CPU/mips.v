// P6 五级流水线。模块通过顶层端口连接外部指令存储器和数据存储器。
// M 级根据访存宽度和地址生成写掩码，W 级输出最终寄存器写回信息。
// D/E 优先从 M 级转发，再检查 W 级。Tuse/Tnew 判断寄存器冒险，HI/LO 冒险单独判断。
// 暂停时保持 F/D，向 E 送入气泡。跳转在 D 级决定，延迟槽默认继续执行。
// 文件末尾保留扩展接口，默认值代表基础指令的行为。
`default_nettype none
`include "instruction_encodings.v"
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
    // ============================================================
    // 数据通路信号。寄存器编号为 5 位，寄存器读值为 32 位。
    // ============================================================
    // ---------------- F ----------------
    wire [31:0] co_fetch_pc;
    wire [31:0] co_fetch_instruction;
    wire        n671c90d0;             // 0 = 进 D 时变气泡（作废延迟槽）
    wire [31:0] co_default_next_pc;             // 按 n98a91920 算的下一条 PC
    wire [31:0] co_next_pc;                 // 【钩】最终下一条 PC

    // ---------------- D ----------------
    wire [31:0] pc_d;
    wire [31:0] n14ea1ec9;
    wire        valid_d;
    wire [ 4:0] n8e7ba2df;
    wire [ 4:0] nbd405c0b;
    wire [ 4:0] nbea212fe;
    wire [15:0] n52a59f96;
    wire [31:0] n6067e5ec;               // GRF 读出的值
    wire [31:0] n344d8323;
    wire [31:0] rd1_d_fwd;           // 转发后的值：D 级比较、跳转、送进 co_decode_execute_reg 都用它
    wire [31:0] rd2_d_fwd;
    wire [ 3:0] n211f754b;             // 特殊指令编号，气泡为 0
    wire [ 3:0] n98a91920;
    wire [ 3:0] n2b0c3f33;
    wire [ 1:0] n1bcfb1fc;
    wire [ 1:0] n02aad5cf;
    wire        nc87ced0f;
    wire [31:0] n6d69cfa5;
    wire [31:0] n6848daaf;          // pc_d + 4 + sext(imm) << 2
    wire [31:0] nddbf9886;          // {n6d69cfa5[31:28], instr_index, 00}
    wire        n7f967cff;          // branch_compare.v 比出来的跳不跳
    wire        nb1f8f466;            // 【钩】na714b29b 类最终跳不跳
    wire        n5bd10e0a;           // 【钩】1 = 作废延迟槽
    wire        ncac0edfd;              // 【钩】条件，随指令流到 E/M/W
    wire [31:0] nc499772c;               // 【钩】备用 32 位值，随指令流到 E/M/W
    wire [31:0] n62bf9731;              // 【钩】第二个备用 32 位值，用法同 n1b277e74
    wire [ 4:0] nd0102402;                // 【钩】第三读口读哪个寄存器，0 = 不用
    wire [ 1:0] nc4fb640b;           // 【钩】第三读口的 Tuse，不用填 n8fbb7b59
    wire [31:0] n4dfcd6cd;               // 第三读口读出的值
    wire [31:0] nefd1ef6b;           // 转发后的值

    // ---------------- E ----------------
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
    wire        n84a778ec;           // co_decode_execute_reg 传来的 cond
    wire        n4c5aa80f;              // 【钩】
    wire [31:0] nf7969380;
    wire [31:0] n77c9edb5;               // 【钩】
    wire [31:0] n20a86ece;
    wire [31:0] n3e2ab23d;              // 【钩】
    wire [ 4:0] n95527b81;                // 第三读口编号（随指令往下传）
    wire [31:0] n8496b42e;
    wire [31:0] n1cea30fe;
    wire [31:0] nc33ef41f;       // co_execute_stage 算的结果
    wire [31:0] alu_out_e;           // 【钩】E 级最终结果（访存类就是地址）
    wire [31:0] n548b1035;                // 当前 n157251cc / n5a60fd19
    wire [31:0] nab0a7199;
    wire        co_start_multiply_divide;
    wire        co_multiply_divide_busy;
    wire        nd8dadf2a;                // E 级这条是 mthi / mtlo（n157251cc/n5a60fd19 这一拍末才写进去）; D 级就读 n157251cc/n5a60fd19 的新指令用: n9b55b2a8 = (n211f754b == N) && nd8dadf2a;
    wire        ne68b90d4;
    wire [ 4:0] nce9592c6;
    wire        n08ecb107;            // 【钩】
    wire [ 4:0] nbf1201f0;          // 【钩】
    wire [ 4:0] n0139713d;      // 【钩】另一个可能的目的（只给暂停用），0 = 没有
    wire        nbd52084d;  // 【钩】1 = 目的完全不知道，谁读都按"可能冲突"处理
    wire [31:0] nfda2f1cc;      // 默认候选 = nbf1201f0、n0139713d 两位；unknown = 1 时全 1
    wire [31:0] n124070fe;          // 【钩】追加候选：第 n98ac43b8 位 = 1 表示还可能写 $n98ac43b8（加在默认候选之上，默认全 0）
    wire [31:0] nce1ff217;      // 暂停查的 = 默认候选 | 追加候选

    // ---------------- M ----------------
    wire [31:0] pc_m;
    wire [31:0] nb2bd9d65;
    wire        valid_m;
    wire [ 4:0] nc4790300;
    wire [ 4:0] nc4a7a1e1;
    wire [ 4:0] n17fc2697;
    wire [31:0] nc033afa0;
    wire [31:0] n6731fedc;
    wire [31:0] nbffb35f1;           // W → M 转发后的值
    wire [31:0] rd2_m_fwd;
    wire [31:0] n5bfdac5d;
    wire [ 3:0] n6ebe6b05;
    wire [ 3:0] n5fe069fe;
    wire [ 1:0] nd0eaa31e;
    wire [ 1:0] n878b0004;
    wire        na73d187e;
    wire        nf278d21d;              // 【钩】
    wire [31:0] n9668925f;
    wire [31:0] n9ffdb950;               // 【钩】
    wire [31:0] ndafcc84d;
    wire [31:0] n4fe1c12d;              // 【钩】
    wire [ 4:0] n10efb849;
    wire [31:0] na37bc9a7;
    wire [31:0] n999ff088;           // W → M 转发后的值
    wire        n75e97b9a;         // co_instruction_control 的 n93d34310（未门控）
    wire [ 3:0] n7f0bcc02;
    wire        n7225d904;         // 带 n7fd971d6 的默认写使能
    wire        n4c6cd41e;             // 【钩】最终写使能
    wire [31:0] dm_addr_m;           // 【钩】访存地址，默认 n5bfdac5d
    wire [31:0] nc48e8b0a;          // 【钩】要存的原值（未挪位），默认 rd2_m_fwd
    wire [ 3:0] ncadfe1e3;
    wire [ 3:0] n3a3c928b;         // 【钩】最终字节使能
    wire [31:0] dm_rdata_m_raw;      // 按 n04fb6848 挑选扩展后的读数
    wire [31:0] n1fcb7338;          // 【钩】最终读数（存进 co_memory_writeback_reg）；外部整字是 m_data_rdata
    wire        n11cb8f06;
    wire [ 4:0] nbfe5697b;
    wire [31:0] ne381ff39;
    wire        n8651bea0;            // 【钩】
    wire [ 4:0] n70e8c39c;          // 【钩】
    wire [31:0] n0dacd15b;         // 【钩】（Tnew 到 0 才会被转发）
    wire [ 4:0] n3fe7072f;      // 【钩】
    wire        na8cca039;  // 【钩】
    wire [31:0] nf7893302;
    wire [31:0] n4d450a7e;          // 【钩】
    wire [31:0] n45041911;

    // ---------------- W ----------------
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
    wire        na2520088;              // 【钩】
    wire [31:0] ne33e8724;
    wire [31:0] n68392aff;               // 【钩】
    wire [31:0] nca1a0a52;
    wire [31:0] n4ad4bf93;              // 【钩】
    wire [ 4:0] ne6a12d69;
    wire [31:0] nd363f066;
    wire        n493972e7;
    wire [ 4:0] n2ddbbf80;
    wire [31:0] n1f6fb383;
    wire        grf_we_w;            // 【钩】W → GRF 写口
    wire [ 4:0] grf_addr_w;          // 【钩】
    wire [31:0] grf_wdata_w;         // 【钩】

    // ============================================================
    // 暂停
    // ============================================================
    // E/M 两级的写者 "可能写我要读的寄存器"且数还没出来（Tnew > Tuse）就停。
    // 可能写 = grf_addr_x、grf_alt_addr_x，或 grf_addr_unknown_x = 1（默认候选 grf_cand_x_raw），再并上追加候选 grf_cand_x。W 级 Tnew 恒为 0，不用查。
    // 读者有三路：ne2481234、nea89b91e、第三读口 r3（平时是 $0，不会停）。
    wire stall;
    wire nbf14c785, n00f3653c, ne9097c68, n673a7602, n1e003abe, n761ef98b;
    wire na4caa048;
    wire n9b55b2a8;                // 【钩】额外暂停条件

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
    // 读写 n157251cc/n5a60fd19 的指令：乘除正在算（n8d611c00）或这一拍刚启动（n677c97f1）都要等
    assign na4caa048  = nc87ced0f && (co_multiply_divide_busy || co_start_multiply_divide);
    assign nd8dadf2a = valid_e && nb0038f1b[31:26] == `nd765bd3a && (nb0038f1b[5:0] == `ned6162fb || nb0038f1b[5:0] == `n344253ce);
    assign stall = nbf14c785 || n00f3653c || ne9097c68 || n673a7602 || n1e003abe || n761ef98b || na4caa048 || n9b55b2a8;

    // ============================================================
    // 对外端口
    // ============================================================
    assign i_inst_addr   = co_fetch_pc;
    assign co_fetch_instruction       = i_inst_rdata;
    assign m_data_addr   = dm_addr_m;
    assign m_data_byteen = n3a3c928b;
    assign m_inst_addr   = pc_m;
    assign w_grf_we      = grf_we_w;
    assign w_grf_addr    = grf_addr_w;
    assign w_grf_wdata   = grf_wdata_w;
    assign w_inst_addr   = pc_w;

    // ============================================================
    // F
    // ============================================================
    // 跳转都在 D 级决定，目标用 D 级指令自己的 co_current_pc；不跳就是 F 级顺序 +4。
    assign co_default_next_pc = (n98a91920 == `na714b29b && nb1f8f466) ? n6848daaf
                   : (n98a91920 == `ndd714b67)                 ? rd1_d_fwd
                   : (n98a91920 == `n277fb7db)                ? nddbf9886
                   :                                         co_fetch_pc + 4;
    assign n671c90d0 = ~n5bd10e0a;

    co_fetch_stage nd68d8219 (
        .clk (clk),
        .reset (reset),
        .n3d1f5ca3 (~stall),
        .co_next_pc (co_next_pc),
        .co_fetch_pc (co_fetch_pc)
    );

    co_fetch_decode_reg n93ea3596 (
        .clk (clk),
        .reset (reset),
        .n063a28f0 (1'h0),
        .n3d1f5ca3 (~stall),
        .co_fetch_pc (co_fetch_pc),
        .co_fetch_instruction (co_fetch_instruction),
        .n671c90d0 (n671c90d0),
        .pc_d (pc_d),
        .n14ea1ec9 (n14ea1ec9),
        .valid_d (valid_d)
    );

    // ============================================================
    // D
    // ============================================================
    assign nbea212fe       = n14ea1ec9[15:11];
    assign n52a59f96    = n14ea1ec9[15:0];
    assign n6d69cfa5      = pc_d + 4;
    assign n6848daaf = n6d69cfa5 + {{14{n52a59f96[15]}}, n52a59f96, 2'h0};
    assign nddbf9886 = {n6d69cfa5[31:28], n14ea1ec9[25:0], 2'h0};

    co_decode_stage n19e78ca3 (
        .clk (clk),
        .reset (reset),
        .n14ea1ec9 (n14ea1ec9),
        .valid_d (valid_d),
        .grf_we_w (grf_we_w),
        .grf_addr_w (grf_addr_w),
        .grf_wdata_w (grf_wdata_w),
        .n8e7ba2df (n8e7ba2df),
        .nbd405c0b (nbd405c0b),
        .n6067e5ec (n6067e5ec),
        .n344d8323 (n344d8323),
        .nd0102402 (nd0102402),
        .n4dfcd6cd (n4dfcd6cd),
        .n98a91920 (n98a91920),
        .n2b0c3f33 (n2b0c3f33),
        .n1bcfb1fc (n1bcfb1fc),
        .n02aad5cf (n02aad5cf),
        .nc87ced0f (nc87ced0f),
        .n211f754b (n211f754b)
    );

    // 转发 M/W → D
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

    co_branch_compare nd62ad36a (
        .n0cd2beb7 (rd1_d_fwd),
        .n1bf879db (rd2_d_fwd),
        .n293b1d47 (n2b0c3f33),
        .nf7cc9d39 (n7f967cff)
    );

    // 暂停时 n063a28f0：往 E 塞气泡
    co_decode_execute_reg n8c6e89d1 (
        .clk (clk),
        .reset (reset),
        .n063a28f0 (stall),
        .n3d1f5ca3 (1'h1),
        .pc_d (pc_d),
        .n14ea1ec9 (n14ea1ec9),
        .valid_d (valid_d),
        .n6067e5ec (rd1_d_fwd),
        .n344d8323 (rd2_d_fwd),
        .ncac0edfd (ncac0edfd),
        .nc499772c (nc499772c),
        .n62bf9731 (n62bf9731),
        .nd0102402 (nd0102402),
        .n4dfcd6cd (nefd1ef6b),
        .pc_e (pc_e),
        .nb0038f1b (nb0038f1b),
        .valid_e (valid_e),
        .n5f770625 (n5f770625),
        .nd5b96080 (nd5b96080),
        .n4c5aa80f (n84a778ec),
        .n95527b81 (n95527b81),
        .n8496b42e (n8496b42e),
        .n77c9edb5 (nf7969380),
        .n3e2ab23d (n20a86ece)
    );

    // ============================================================
    // E
    // ============================================================
    assign n5900c4e2 = nb0038f1b[25:21];
    assign n3863b58e = nb0038f1b[20:16];
    assign ne2ad2bb7 = nb0038f1b[15:11];

    co_instruction_control n1a2ad1b6 (
        .co_instruction_word (nb0038f1b),
        .n607b0dc5 (nc17a2111),
        .n2a216568 (n414c2698)
    );
    assign n2fe445f2 = valid_e ? n414c2698 : 4'b0;

    // 转发 M/W → E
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

    co_execute_stage na65e3ca6 (
        .clk (clk),
        .reset (reset),
        .nb0038f1b (nb0038f1b),
        .valid_e (valid_e),
        .n5f770625 (rd1_e_fwd),
        .nd5b96080 (rd2_e_fwd),
        .alu_out_e (nc33ef41f),
        .n548b1035 (n548b1035),
        .nab0a7199 (nab0a7199),
        .co_start_multiply_divide (co_start_multiply_divide),
        .co_multiply_divide_busy (co_multiply_divide_busy)
    );

    // E 级只要 "写不写、写谁 "给暂停用；数还没出来，数据端口接 0
    co_writeback_stage ne4954309 (
        .n7fd971d6 (valid_e),
        .co_instruction_word (nb0038f1b),
        .co_current_pc (pc_e),
        .n77f53680 (32'h0),
        .n1adc5c79 (32'h0),
        .n755106ad (32'h0),
        .n6baaed05 (32'h0),
        .n1b277e74 (32'h0),
        .n1fcfc924 (ne68b90d4),
        .ncd731886 (nce9592c6),
        .n5b8825de ()
    );

    co_execute_memory_reg nf576c988 (
        .clk (clk),
        .reset (reset),
        .n063a28f0 (1'h0),
        .n3d1f5ca3 (1'h1),
        .pc_e (pc_e),
        .nb0038f1b (nb0038f1b),
        .valid_e (valid_e),
        .alu_out_e (alu_out_e),
        .n5f770625 (rd1_e_fwd),
        .nd5b96080 (rd2_e_fwd),
        .n4c5aa80f (n4c5aa80f),
        .n77c9edb5 (n77c9edb5),
        .n3e2ab23d (n3e2ab23d),
        .n95527b81 (n95527b81),
        .n8496b42e (n1cea30fe),
        .pc_m (pc_m),
        .nb2bd9d65 (nb2bd9d65),
        .valid_m (valid_m),
        .n5bfdac5d (n5bfdac5d),
        .nc033afa0 (nc033afa0),
        .n6731fedc (n6731fedc),
        .nf278d21d (na73d187e),
        .n10efb849 (n10efb849),
        .na37bc9a7 (na37bc9a7),
        .n9ffdb950 (n9668925f),
        .n4fe1c12d (ndafcc84d)
    );

    // ============================================================
    // M
    // ============================================================
    assign nc4790300 = nb2bd9d65[25:21];
    assign nc4a7a1e1 = nb2bd9d65[20:16];
    assign n17fc2697 = nb2bd9d65[15:11];

    co_instruction_control n2d88b969 (
        .co_instruction_word (nb2bd9d65),
        .n607b0dc5 (nd0eaa31e),
        .n93d34310 (n75e97b9a),
        .n04fb6848 (n7f0bcc02),
        .n2a216568 (n6ebe6b05)
    );
    assign n5fe069fe     = valid_m ? n6ebe6b05 : 4'b0;
    assign n878b0004      = (nd0eaa31e == 0) ? 2'b0 : nd0eaa31e - 2'b1;   // 过了一拍，少 1
    assign n7225d904 = valid_m & n75e97b9a;

    // 转发 W → M：两路都修正，存储、M 级比较、送进 co_memory_writeback_reg 都用 _fwd
    assign nbffb35f1 = (nc4790300 == 0)                      ? 32'h0
                     : (nc4790300 == grf_addr_w && grf_we_w) ? grf_wdata_w
                     :                                    nc033afa0;
    assign rd2_m_fwd = (nc4a7a1e1 == 0)                      ? 32'h0
                     : (nc4a7a1e1 == grf_addr_w && grf_we_w) ? grf_wdata_w
                     :                                    n6731fedc;
    assign n999ff088 = (n10efb849 == 0)                      ? 32'h0
                     : (n10efb849 == grf_addr_w && grf_we_w) ? grf_wdata_w
                     :                                    na37bc9a7;

    co_memory_access_stage nf4324956 (
        .n93249572 (dm_addr_m),
        .n04fb6848 (n7f0bcc02),
        .n7f2af3c2 (n4c6cd41e),
        .n061248c0 (nc48e8b0a),
        .nc9970214 (m_data_rdata),
        .n807ebc60 (ncadfe1e3),
        .nd43ff5fe (m_data_wdata),
        .n52aa92b1 (dm_rdata_m_raw)
    );

    // M 级写回信息给转发用；nfe7cc791 在 M 级还没出数（Tnew 没到 0，不会被转发），读数接 0
    co_writeback_stage n63b9ee51 (
        .n7fd971d6 (valid_m),
        .co_instruction_word (nb2bd9d65),
        .co_current_pc (pc_m),
        .n77f53680 (nbffb35f1),
        .n1adc5c79 (rd2_m_fwd),
        .n755106ad (n5bfdac5d),
        .n6baaed05 (32'h0),
        .n1b277e74 (n9ffdb950),
        .n1fcfc924 (n11cb8f06),
        .ncd731886 (nbfe5697b),
        .n5b8825de (ne381ff39)
    );

    co_memory_writeback_reg ndd4ac05a (
        .clk (clk),
        .reset (reset),
        .n063a28f0 (1'h0),
        .n3d1f5ca3 (1'h1),
        .pc_m (pc_m),
        .nb2bd9d65 (nb2bd9d65),
        .valid_m (valid_m),
        .n5bfdac5d (n5bfdac5d),
        .n1fcb7338 (n1fcb7338),
        .nc033afa0 (nbffb35f1),
        .n6731fedc (rd2_m_fwd),
        .nf278d21d (nf278d21d),
        .n9ffdb950 (n9ffdb950),
        .n4fe1c12d (n4fe1c12d),
        .n10efb849 (n10efb849),
        .na37bc9a7 (n999ff088),
        .pc_w (pc_w),
        .ne6c0d8e1 (ne6c0d8e1),
        .valid_w (valid_w),
        .nb1512d90 (nb1512d90),
        .nf79cd7af (nf79cd7af),
        .nc73facde (nc73facde),
        .n21ecf4bc (n21ecf4bc),
        .na2520088 (n4fc2077c),
        .ne6a12d69 (ne6a12d69),
        .nd363f066 (nd363f066),
        .n68392aff (ne33e8724),
        .n4ad4bf93 (nca1a0a52)
    );

    // ============================================================
    // W
    // ============================================================
    assign n66aaf242 = ne6c0d8e1[25:21];
    assign nfe1718cf = ne6c0d8e1[20:16];
    assign n608589b7 = ne6c0d8e1[15:11];

    co_instruction_control n38ddd920 (
        .co_instruction_word (ne6c0d8e1),
        .n2a216568 (n540c6241)
    );
    assign n0975bd57 = valid_w ? n540c6241 : 4'b0;

    co_writeback_stage n0b1b1fff (
        .n7fd971d6 (valid_w),
        .co_instruction_word (ne6c0d8e1),
        .co_current_pc (pc_w),
        .n77f53680 (nc73facde),
        .n1adc5c79 (n21ecf4bc),
        .n755106ad (nb1512d90),
        .n6baaed05 (nf79cd7af),
        .n1b277e74 (n68392aff),
        .n1fcfc924 (n493972e7),
        .ncd731886 (n2ddbbf80),
        .n5b8825de (n1f6fb383)
    );

    // ============================================================
    // 考场加指令区
    // ============================================================
    // 每个钩子一行，默认值 = 普通指令的行为。新指令在 instruction_control.v 编了 n2a216568 后，
    // 只改需要的那几行：  钩子 = (itype_x == N) ? 新行为 : 默认;
    //
    // 能用的数（x = d/e/m/w）：
    //   rd1_x_fwd / rd2_x_fwd   D/E/M 级 ne2481234、nea89b91e 的最新值（W 级是 nc73facde / n21ecf4bc）
    //   alu_out_e/m/w           E 级结果；n548b1035 / nab0a7199 当前 n157251cc、n5a60fd19
    //   nd8dadf2a                    E 级是 mthi / mtlo。新指令在 D 级就读 n548b1035 / nab0a7199 时: n9b55b2a8 = (n211f754b == N) && nd8dadf2a;
    //   n1fcb7338/w            处理后的读数；m_data_rdata 是 M 级外部读出的整字
    //   rs_x rt_x rd_x n52a59f96 pc_x n6d69cfa5 n6848daaf nddbf9886 n7f967cff
    //   cond_x / tmp_x          自己定义的条件 / 32 位值，在哪级算好就从哪级往后带
    //   tmp2_x                  第二个 32 位值，用法同 tmp_x（比如一个放编号、一个放算出来的数）
    //   r3_x  rd3_x_fwd         第三读口：D 级填 nd0102402 / nc4fb640b，之后各级 n4dfcd6cd/e/m_fwd 是它的最新值（W 级 nd363f066）
    //
    // 三条规矩：
    //   1. 条件在哪级确定，就从那级起每一级都用它（如 E 定 → E/M/W 的 grf_we_x 都改）。
    //   2. 目的在 W 之前定不下来，要把 "可能写谁"报给暂停（E、M 两级都要想；三种写法从简到繁）：
    //        两个候选     →  grf_alt_addr_x 填第二个（第一个就是 grf_addr_x）。例：nea89b91e 或 $31 → n0139713d = 5'd31
    //        完全不知道   →  grf_addr_unknown_x = 1（能对，但多停，卡周期的点会 TLE）
    //        三个以上候选 →  多出来的填进 grf_cand_x（grf_addr_x 那一位默认就在，不用写；只报真可能的）。
    //                        例：nea89b91e 或 $0–$15 → 32'h0000ffff；编号 ≥ nea89b91e → ~32'b0 << n3863b58e；偶数号 → 32'h55555555
    //   3. M 级能用读数做判断，不代表 nfe7cc791 能提前转发；Tnew 照实填。
    // 题型速查见 "加指令接口.nef87295b"。

    // ---- D ----
    assign nb1f8f466    = n7f967cff;
    assign n5bd10e0a   = 1'h0;
    assign co_next_pc         = co_default_next_pc;
    assign ncac0edfd      = 1'h0;
    assign nc499772c       = 32'h0;
    assign n62bf9731      = 32'h0;
    assign n9b55b2a8 = 1'h0;
    assign nd0102402        = 5'b0;
    assign nc4fb640b   = `n8fbb7b59;

    // ---- E ----
    // 【掩码速查】grf_cand_x 第 n98ac43b8 位 = 1 表示可能写 $n98ac43b8 —— 里面放的是 "位 "，不是寄存器编号：
    //   编号做 | 或 + 不等于把那几位置 1（20 | 21 = 21）；要置位就先写出几个 1，再左移到起始编号
    //   只有 $n             32'b1 << n
    //   $n 起连续 2/4/8 个  32'b11 << n / 32'hf << n / 32'hff << n
    //   $n 及以上           ~32'b0 << n
    //   $n 及以下           ~32'b0 >> (31 - n)
    //   零散几个            (32'b1 << n0cd2beb7) | (32'b1 << n1bf879db)
    //   按 4 个一组对齐     起点 = {rt_x[4:2], 2'b00}（nea89b91e = $22 → $20，掩码 32'hf << 20 = 32'h00f00000）
    //   位宽常数            5 位最大 = 2^5 - 1 = 31（不是 15）；n 位全 1 直接写 {n{1'b1}}，别心算
    //   写完拿一个具体 nea89b91e 手算一遍，或在 tb 里把 grf_cand_x 打印出来对
    assign n4c5aa80f             = n84a778ec;
    assign n77c9edb5              = nf7969380;
    assign n3e2ab23d             = n20a86ece;
    assign alu_out_e          = nc33ef41f;
    assign n08ecb107           = ne68b90d4;
    assign nbf1201f0         = nce9592c6;
    assign n0139713d     = 5'b0;
    assign nbd52084d = 1'h0;
    assign n124070fe         = 32'h0;

    // ---- M ----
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

    // ---- W ----
    assign na2520088      = n4fc2077c;
    assign n68392aff       = ne33e8724;
    assign n4ad4bf93      = nca1a0a52;
    assign grf_we_w    = n493972e7;
    assign grf_addr_w  = n2ddbbf80;
    assign grf_wdata_w = n1f6fb383;
endmodule
`default_nettype wire
