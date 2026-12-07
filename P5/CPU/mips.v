// P5 五级流水线。F 取指、D 译码、E 执行、M 访存、W 写回。
// 指令、有效位、操作数和扩展状态经过级间寄存器，各级重新译码所需控制信号。
// D/E 优先从 M 级转发，再检查 W 级。M 级结果尚未就绪时，按 Tuse/Tnew 决定暂停。
// 暂停时保持 F/D，向 E 送入气泡。跳转在 D 级决定，延迟槽默认继续执行。
// 文件末尾的扩展接口给出各级的最终值，转发、暂停和两个写口都使用这些值。
`default_nettype none
`include "instruction_encodings.v"
module mips (
    input wire clk,
    input wire reset
);
    // ============================================================
    // 数据通路信号。寄存器编号为 5 位，寄存器读值为 32 位。
    // ============================================================
    // ---------------- F ----------------
    wire [31:0] co_fetch_pc;
    wire [31:0] co_fetch_instruction;
    wire        n23235156;             // 0 = 进 D 时变气泡（作废延迟槽）
    wire [31:0] co_default_next_pc;             // 按 ne3de1bef 算的下一条 PC
    wire [31:0] co_next_pc;                 // 【钩】最终下一条 PC

    // ---------------- D ----------------
    wire [31:0] pc_d;
    wire [31:0] n8a4863be;
    wire        valid_d;
    wire [ 4:0] nae023b22;
    wire [ 4:0] n149e90c9;
    wire [ 4:0] n853a4baf;
    wire [15:0] nafcf8dca;
    wire [31:0] nbe869dc8;               // GRF 读出的值
    wire [31:0] n8078c206;
    wire [31:0] rd1_d_fwd;           // 转发后的值：D 级比较、跳转、送进 co_decode_execute_reg 都用它
    wire [31:0] rd2_d_fwd;
    wire [ 3:0] n3f11e108;             // 特殊指令编号，气泡为 0
    wire [ 3:0] ne3de1bef;
    wire [ 3:0] n39a8abb2;
    wire [ 1:0] n020703d5;
    wire [ 1:0] n22dc60dd;
    wire [31:0] n4a44044f;
    wire [31:0] n06dd27bf;          // pc_d + 4 + sext(imm) << 2
    wire [31:0] n54ab432b;          // {n4a44044f[31:28], instr_index, 00}
    wire        n5e9a08b7;          // branch_compare.v 比出来的跳不跳
    wire        n0b6ff2ba;            // 【钩】nc4eb35bc 类最终跳不跳
    wire        n7690a187;           // 【钩】1 = 作废延迟槽
    wire        nb562a170;              // 【钩】条件，随指令流到 E/M/W
    wire [31:0] n7282c0ec;               // 【钩】备用 32 位值，随指令流到 E/M/W
    wire [ 4:0] naa2f7ccd;                // 【钩】第三读口读哪个寄存器，0 = 不用
    wire [ 1:0] nb24c8115;           // 【钩】第三读口的 Tuse，不用填 nbcaf8814
    wire [31:0] n822f97e5;               // 第三读口读出的值
    wire [31:0] n9240baa4;           // 转发后的值

    // ---------------- E ----------------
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
    wire        nfe6f1e1e;           // co_decode_execute_reg 传来的 cond
    wire        nf94416b5;              // 【钩】
    wire [31:0] n4186bd20;
    wire [31:0] nd73c0b16;               // 【钩】
    wire [ 4:0] n955a2fdb;                // 第三读口编号（随指令往下传）
    wire [31:0] n1427c405;
    wire [31:0] ne5bf2914;
    wire [31:0] n2ee59dc6;       // co_execute_stage 算的结果
    wire [31:0] alu_out_e;           // 【钩】E 级最终结果（访存类就是地址）
    wire        n47e12d3a;
    wire [ 4:0] n5424e81f;
    wire        n0fa6bcb1;            // 【钩】
    wire [ 4:0] n61dd09d3;          // 【钩】
    wire [ 4:0] n971ec7b4;      // 【钩】另一个可能的目的（只给暂停用），0 = 没有
    wire        n9c08b879;  // 【钩】1 = 目的完全不知道，谁读都按"可能冲突"处理
    wire [31:0] n1e5f2b38;      // 默认候选 = n61dd09d3、n971ec7b4 两位；unknown = 1 时全 1
    wire [31:0] n1c1b66cb;          // 【钩】追加候选：第 ne521d1a6 位 = 1 表示还可能写 $ne521d1a6（加在默认候选之上，默认全 0）
    wire [31:0] n367b386d;      // 暂停查的 = 默认候选 | 追加候选

    // ---------------- M ----------------
    wire [31:0] pc_m;
    wire [31:0] n0073e79b;
    wire        valid_m;
    wire [ 4:0] nfd92d9ed;
    wire [ 4:0] n72f2abb7;
    wire [ 4:0] nbd7df1cc;
    wire [31:0] n923ff1a9;
    wire [31:0] nfb00e780;
    wire [31:0] n634d0dd9;           // W → M 转发后的值
    wire [31:0] rd2_m_fwd;
    wire [31:0] n10c52b2b;
    wire [ 3:0] n8b4f1a26;
    wire [ 3:0] n0106abcc;
    wire [ 1:0] n7fe89751;
    wire [ 1:0] nbff04df6;
    wire        n5a520827;
    wire        n70d40863;              // 【钩】
    wire [31:0] nc7daee4c;
    wire [31:0] nd64cf243;               // 【钩】
    wire [ 4:0] nce8f1cb8;
    wire [31:0] n0244d960;
    wire [31:0] nf5356225;           // W → M 转发后的值
    wire        ne0f68b66;         // co_instruction_control 的 n564c1937（未门控）
    wire        nb862349d;         // 带 n9a45e36e 的默认写使能
    wire        nb2791a31;             // 【钩】最终写使能
    wire [31:0] dm_addr_m;           // 【钩】访存地址，默认 n10c52b2b
    wire [31:0] nfc6ff2c2;          // 【钩】要存的数，默认 rd2_m_fwd
    wire [31:0] dm_rdata_m_raw;      // DM 读出的数
    wire [31:0] n707eb350;          // 【钩】最终读数（存进 co_memory_writeback_reg）
    wire        n641945e9;
    wire [ 4:0] nf9320d26;
    wire [31:0] nc18cd488;
    wire        n08f151d8;            // 【钩】
    wire [ 4:0] n00c5f2be;          // 【钩】
    wire [31:0] nf720d117;         // 【钩】（Tnew 到 0 才会被转发）
    wire [ 4:0] n89d435de;      // 【钩】
    wire        n10d8aa99;  // 【钩】
    wire [31:0] n64449263;
    wire [31:0] nfd66b130;          // 【钩】
    wire [31:0] n26312e7a;

    // ---------------- W ----------------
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
    wire        nd3487604;              // 【钩】
    wire [31:0] n90e9f9dd;
    wire [31:0] nf43b1d18;               // 【钩】
    wire [ 4:0] na4759719;
    wire [31:0] nb9b0366a;
    wire        ndadcb4ba;
    wire [ 4:0] nbb56d0c1;
    wire [31:0] n42025b99;
    wire        grf_we_w;            // 【钩】W → GRF 写口
    wire [ 4:0] grf_addr_w;          // 【钩】
    wire [31:0] grf_wdata_w;         // 【钩】

    // ============================================================
    // 暂停
    // ============================================================
    // E/M 两级的写者 "可能写我要读的寄存器"且数还没出来（Tnew > Tuse）就停。
    // 可能写 = grf_addr_x、grf_alt_addr_x，或 grf_addr_unknown_x = 1（默认候选 grf_cand_x_raw），再并上追加候选 grf_cand_x。W 级 Tnew 恒为 0，不用查。
    // 读者有三路：n50529732、n170a4080、第三读口 r3（平时是 $0，不会停）。
    wire stall;
    wire n20aba827, n71ff820b, n91048242, nf0b26f84, na701aad4, n25172a52;
    wire n009bd617;                // 【钩】额外暂停条件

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

    // ============================================================
    // F
    // ============================================================
    // 跳转都在 D 级决定，目标用 D 级指令自己的 co_current_pc；不跳就是 F 级顺序 +4。
    assign co_default_next_pc = (ne3de1bef == `nc4eb35bc && n0b6ff2ba) ? n06dd27bf
                   : (ne3de1bef == `n4a7a5956)                 ? rd1_d_fwd
                   : (ne3de1bef == `ne10e21e7)                ? n54ab432b
                   :                                         co_fetch_pc + 4;
    assign n23235156 = ~n7690a187;

    co_fetch_stage n94846319 (
        .clk (clk),
        .reset (reset),
        .n59d99b0b (~stall),
        .co_next_pc (co_next_pc),
        .co_fetch_pc (co_fetch_pc),
        .co_fetch_instruction (co_fetch_instruction)
    );

    co_fetch_decode_reg n2e4d1ab4 (
        .clk (clk),
        .reset (reset),
        .n776476bb (1'h0),
        .n59d99b0b (~stall),
        .co_fetch_pc (co_fetch_pc),
        .co_fetch_instruction (co_fetch_instruction),
        .n23235156 (n23235156),
        .pc_d (pc_d),
        .n8a4863be (n8a4863be),
        .valid_d (valid_d)
    );

    // ============================================================
    // D
    // ============================================================
    assign n853a4baf       = n8a4863be[15:11];
    assign nafcf8dca    = n8a4863be[15:0];
    assign n4a44044f      = pc_d + 4;
    assign n06dd27bf = n4a44044f + {{14{nafcf8dca[15]}}, nafcf8dca, 2'h0};
    assign n54ab432b = {n4a44044f[31:28], n8a4863be[25:0], 2'h0};

    co_decode_stage n8a942eba (
        .clk (clk),
        .reset (reset),
        .n8a4863be (n8a4863be),
        .valid_d (valid_d),
        .grf_we_w (grf_we_w),
        .grf_addr_w (grf_addr_w),
        .grf_wdata_w (grf_wdata_w),
        .nae023b22 (nae023b22),
        .n149e90c9 (n149e90c9),
        .nbe869dc8 (nbe869dc8),
        .n8078c206 (n8078c206),
        .naa2f7ccd (naa2f7ccd),
        .n822f97e5 (n822f97e5),
        .ne3de1bef (ne3de1bef),
        .n39a8abb2 (n39a8abb2),
        .n020703d5 (n020703d5),
        .n22dc60dd (n22dc60dd),
        .n3f11e108 (n3f11e108)
    );

    // 转发 M/W → D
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

    co_branch_compare n6afaa154 (
        .nb525722d (rd1_d_fwd),
        .nac635424 (rd2_d_fwd),
        .naf955e53 (n39a8abb2),
        .ne0343b32 (n5e9a08b7)
    );

    // 暂停时 n776476bb：往 E 塞气泡
    co_decode_execute_reg n46c2e7e1 (
        .clk (clk),
        .reset (reset),
        .n776476bb (stall),
        .n59d99b0b (1'h1),
        .pc_d (pc_d),
        .n8a4863be (n8a4863be),
        .valid_d (valid_d),
        .nbe869dc8 (rd1_d_fwd),
        .n8078c206 (rd2_d_fwd),
        .nb562a170 (nb562a170),
        .n7282c0ec (n7282c0ec),
        .naa2f7ccd (naa2f7ccd),
        .n822f97e5 (n9240baa4),
        .pc_e (pc_e),
        .n04c44f49 (n04c44f49),
        .valid_e (valid_e),
        .nc6a8b675 (nc6a8b675),
        .n6770e0d4 (n6770e0d4),
        .nf94416b5 (nfe6f1e1e),
        .n955a2fdb (n955a2fdb),
        .n1427c405 (n1427c405),
        .nd73c0b16 (n4186bd20)
    );

    // ============================================================
    // E
    // ============================================================
    assign n2602b3c9 = n04c44f49[25:21];
    assign n4aca6891 = n04c44f49[20:16];
    assign nba7615f0 = n04c44f49[15:11];

    co_instruction_control nc4baed9c (
        .co_instruction_word (n04c44f49),
        .n451e89df (ne7094943),
        .nec6b6fd4 (na4407b6a)
    );
    assign ncd14b8e5 = valid_e ? na4407b6a : 4'b0;

    // 转发 M/W → E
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

    co_execute_stage n1f9c0c0b (
        .n04c44f49 (n04c44f49),
        .nc6a8b675 (rd1_e_fwd),
        .n6770e0d4 (rd2_e_fwd),
        .alu_out_e (n2ee59dc6)
    );

    // E 级只要 "写不写、写谁 "给暂停用；数还没出来，数据端口接 0
    co_writeback_stage n7cc7aa59 (
        .n9a45e36e (valid_e),
        .co_instruction_word (n04c44f49),
        .co_current_pc (pc_e),
        .n93752459 (32'h0),
        .n4ba2eb73 (32'h0),
        .n407c7bb7 (32'h0),
        .n71cff8c7 (32'h0),
        .n6271c382 (32'h0),
        .nb8891b01 (n47e12d3a),
        .ndd032bf6 (n5424e81f),
        .n14e66ea8 ()
    );

    co_execute_memory_reg nad0af8e6 (
        .clk (clk),
        .reset (reset),
        .n776476bb (1'h0),
        .n59d99b0b (1'h1),
        .pc_e (pc_e),
        .n04c44f49 (n04c44f49),
        .valid_e (valid_e),
        .alu_out_e (alu_out_e),
        .nc6a8b675 (rd1_e_fwd),
        .n6770e0d4 (rd2_e_fwd),
        .nf94416b5 (nf94416b5),
        .nd73c0b16 (nd73c0b16),
        .n955a2fdb (n955a2fdb),
        .n1427c405 (ne5bf2914),
        .pc_m (pc_m),
        .n0073e79b (n0073e79b),
        .valid_m (valid_m),
        .n10c52b2b (n10c52b2b),
        .n923ff1a9 (n923ff1a9),
        .nfb00e780 (nfb00e780),
        .n70d40863 (n5a520827),
        .nce8f1cb8 (nce8f1cb8),
        .n0244d960 (n0244d960),
        .nd64cf243 (nc7daee4c)
    );

    // ============================================================
    // M
    // ============================================================
    assign nfd92d9ed = n0073e79b[25:21];
    assign n72f2abb7 = n0073e79b[20:16];
    assign nbd7df1cc = n0073e79b[15:11];

    co_instruction_control nee8d042f (
        .co_instruction_word (n0073e79b),
        .n451e89df (n7fe89751),
        .n564c1937 (ne0f68b66),
        .nec6b6fd4 (n8b4f1a26)
    );
    assign n0106abcc     = valid_m ? n8b4f1a26 : 4'b0;
    assign nbff04df6      = (n7fe89751 == 0) ? 2'b0 : n7fe89751 - 2'b1;   // 过了一拍，少 1
    assign nb862349d = valid_m & ne0f68b66;

    // 转发 W → M：两路都修正，存储、M 级比较、送进 co_memory_writeback_reg 都用 _fwd
    assign n634d0dd9 = (nfd92d9ed == 0)                      ? 32'h0
                     : (nfd92d9ed == grf_addr_w && grf_we_w) ? grf_wdata_w
                     :                                    n923ff1a9;
    assign rd2_m_fwd = (n72f2abb7 == 0)                      ? 32'h0
                     : (n72f2abb7 == grf_addr_w && grf_we_w) ? grf_wdata_w
                     :                                    nfb00e780;
    assign nf5356225 = (nce8f1cb8 == 0)                      ? 32'h0
                     : (nce8f1cb8 == grf_addr_w && grf_we_w) ? grf_wdata_w
                     :                                    n0244d960;

    co_memory_access_stage n5592c3bc (
        .clk (clk),
        .reset (reset),
        .n8de1ef6d (dm_addr_m),
        .n3db57cd2 (nb2791a31),
        .nfe5c5307 (nfc6ff2c2),
        .n4bdccf6d (dm_rdata_m_raw)
    );

    // M 级写回信息给转发用；n63f9e547 在 M 级还没出数（Tnew 没到 0，不会被转发），读数接 0
    co_writeback_stage n00967f80 (
        .n9a45e36e (valid_m),
        .co_instruction_word (n0073e79b),
        .co_current_pc (pc_m),
        .n93752459 (n634d0dd9),
        .n4ba2eb73 (rd2_m_fwd),
        .n407c7bb7 (n10c52b2b),
        .n71cff8c7 (32'h0),
        .n6271c382 (nd64cf243),
        .nb8891b01 (n641945e9),
        .ndd032bf6 (nf9320d26),
        .n14e66ea8 (nc18cd488)
    );

    co_memory_writeback_reg n0095f7d1 (
        .clk (clk),
        .reset (reset),
        .n776476bb (1'h0),
        .n59d99b0b (1'h1),
        .pc_m (pc_m),
        .n0073e79b (n0073e79b),
        .valid_m (valid_m),
        .n10c52b2b (n10c52b2b),
        .n707eb350 (n707eb350),
        .n923ff1a9 (n634d0dd9),
        .nfb00e780 (rd2_m_fwd),
        .n70d40863 (n70d40863),
        .nd64cf243 (nd64cf243),
        .nce8f1cb8 (nce8f1cb8),
        .n0244d960 (nf5356225),
        .pc_w (pc_w),
        .n728ace03 (n728ace03),
        .valid_w (valid_w),
        .nd49eefc5 (nd49eefc5),
        .na18fb598 (na18fb598),
        .n65d6c899 (n65d6c899),
        .n87c2a56a (n87c2a56a),
        .nd3487604 (n751afc34),
        .na4759719 (na4759719),
        .nb9b0366a (nb9b0366a),
        .nf43b1d18 (n90e9f9dd)
    );

    // ============================================================
    // W
    // ============================================================
    assign n6b868f17 = n728ace03[25:21];
    assign ncd30c086 = n728ace03[20:16];
    assign n26765e84 = n728ace03[15:11];

    co_instruction_control n19311828 (
        .co_instruction_word (n728ace03),
        .nec6b6fd4 (nd953e1f3)
    );
    assign n94269cde = valid_w ? nd953e1f3 : 4'b0;

    co_writeback_stage n5bca269c (
        .n9a45e36e (valid_w),
        .co_instruction_word (n728ace03),
        .co_current_pc (pc_w),
        .n93752459 (n65d6c899),
        .n4ba2eb73 (n87c2a56a),
        .n407c7bb7 (nd49eefc5),
        .n71cff8c7 (na18fb598),
        .n6271c382 (nf43b1d18),
        .nb8891b01 (ndadcb4ba),
        .ndd032bf6 (nbb56d0c1),
        .n14e66ea8 (n42025b99)
    );

    // ============================================================
    // 考场加指令区
    // ============================================================
    // 每个钩子一行，默认值 = 普通指令的行为。新指令在 instruction_control.v 编了 nec6b6fd4 后，
    // 只改需要的那几行：  钩子 = (itype_x == N) ? 新行为 : 默认;
    //
    // 能用的数（x = d/e/m/w）：
    //   rd1_x_fwd / rd2_x_fwd   D/E/M 级 n50529732、n170a4080 的最新值（W 级是 n65d6c899 / n87c2a56a）
    //   alu_out_e/m/w           E 级结果（访存类就是地址）
    //   n707eb350/w            DM 读出的数
    //   rs_x rt_x rd_x nafcf8dca pc_x n4a44044f n06dd27bf n54ab432b n5e9a08b7
    //   cond_x / tmp_x          自己定义的条件 / 32 位值，在哪级算好就从哪级往后带
    //   r3_x  rd3_x_fwd         第三读口：D 级填 naa2f7ccd / nb24c8115，之后各级 n822f97e5/e/m_fwd 是它的最新值（W 级 nb9b0366a）
    //
    // 三条规矩：
    //   1. 条件在哪级确定，就从那级起每一级都用它（如 E 定 → E/M/W 的 grf_we_x 都改）。
    //   2. 目的在 W 之前定不下来，要把 "可能写谁"报给暂停（E、M 两级都要想；三种写法从简到繁）：
    //        两个候选     →  grf_alt_addr_x 填第二个（第一个就是 grf_addr_x）。例：n170a4080 或 $31 → n971ec7b4 = 5'd31
    //        完全不知道   →  grf_addr_unknown_x = 1（能对，但多停，卡周期的点会 TLE）
    //        三个以上候选 →  多出来的填进 grf_cand_x（grf_addr_x 那一位默认就在，不用写；只报真可能的）。
    //                        例：n170a4080 或 $0–$15 → 32'h0000ffff；编号 ≥ n170a4080 → ~32'b0 << n4aca6891；偶数号 → 32'h55555555
    //   3. M 级能用读数做判断，不代表 n63f9e547 能提前转发；Tnew 照实填。
    // 题型速查见 "加指令接口.md"。

    // ---- D ----
    assign n0b6ff2ba    = n5e9a08b7;
    assign n7690a187   = 1'h0;
    assign co_next_pc         = co_default_next_pc;
    assign nb562a170      = 1'h0;
    assign n7282c0ec       = 32'h0;
    assign n009bd617 = 1'h0;
    assign naa2f7ccd        = 5'b0;
    assign nb24c8115   = `nbcaf8814;

    // ---- E ----
    // 【掩码速查】grf_cand_x 第 ne521d1a6 位 = 1 表示可能写 $ne521d1a6 —— 里面放的是 "位 "，不是寄存器编号：
    //   编号做 | 或 + 不等于把那几位置 1（20 | 21 = 21）；要置位就先写出几个 1，再左移到起始编号
    //   只有 $n             32'b1 << n
    //   $n 起连续 2/4/8 个  32'b11 << n / 32'hf << n / 32'hff << n
    //   $n 及以上           ~32'b0 << n
    //   $n 及以下           ~32'b0 >> (31 - n)
    //   零散几个            (32'b1 << nb525722d) | (32'b1 << nac635424)
    //   按 4 个一组对齐     起点 = {rt_x[4:2], 2'b00}（n170a4080 = $22 → $20，掩码 32'hf << 20 = 32'h00f00000）
    //   位宽常数            5 位最大 = 2^5 - 1 = 31（不是 15）；n 位全 1 直接写 {n{1'b1}}，别心算
    //   写完拿一个具体 n170a4080 手算一遍，或 $display("%h", grf_cand_x) 打出来对
    assign nf94416b5             = nfe6f1e1e;
    assign nd73c0b16              = n4186bd20;
    assign alu_out_e          = n2ee59dc6;
    assign n0fa6bcb1           = n47e12d3a;
    assign n61dd09d3         = n5424e81f;
    assign n971ec7b4     = 5'b0;
    assign n9c08b879 = 1'h0;
    assign n1c1b66cb         = 32'h0;

    // ---- M ----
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

    // ---- W ----
    assign nd3487604      = n751afc34;
    assign nf43b1d18       = n90e9f9dd;
    assign grf_we_w    = ndadcb4ba;
    assign grf_addr_w  = nbb56d0c1;
    assign grf_wdata_w = n42025b99;

    // ============================================================
    // 输出日志（格式与评测一致）
    // ============================================================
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
