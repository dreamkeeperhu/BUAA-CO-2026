// P7 五级流水线，CP0 在 M 级处理精确异常与中断。
// 普通寄存器使用 Tuse/Tnew 判断暂停，HI/LO 与 CP0 依赖单独判断。
// 最早检测到的异常码随指令进入 M 级。异常或中断受理时，抑制当前指令提交，
// 清空更年轻的指令，并从默认入口 0x4180 重新取指。
// eret 在 D 级跳转到 EPC。若 E/M 级还有未完成的 mtc0，D 级先暂停。
// 流水线气泡携带后续待提交指令的 PC 和延迟槽标志，供中断受理时记录。
// 文件末尾集中定义异常入口、状态寄存器更新、写回和其它扩展接口。
`default_nettype none
`include "instruction_encodings.v"
module co_pipeline_core (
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
    input  wire [ 5:0] co_interrupt_lines
);
    // ============================================================
    // 数据通路信号。寄存器编号为 5 位，寄存器读值为 32 位。
    // ============================================================
    // ---------------- F ----------------
    wire [31:0] co_fetch_pc;
    wire [31:0] co_fetch_instruction;
    wire        n4a7c0772;             // 0 = 进 D 时变气泡（作废延迟槽）
    wire [31:0] co_default_next_pc;             // 按 n2fbb1fe2 算的下一条 PC
    wire [31:0] co_next_pc;                 // 【钩】最终下一条 PC（受理异常时被 0x4180 盖掉）
    wire        na9232ff2;            // PC 没对齐或不在 0x3000～0x6ffc
    wire [ 4:0] co_fetch_exception;
    wire        nb49d8532;                // F 级这条在延迟槽里（D 级是跳转类，= n03331e61）
    wire        n03331e61;              // 【钩】D 级这条算不算跳转（决定 F 级那条的 BD），默认 n2fbb1fe2 != n17cf8a11

    // ---------------- D ----------------
    wire [31:0] pc_d;
    wire [31:0] n25d0323f;
    wire        valid_d;
    wire [ 4:0] nbc5be4a5;
    wire [ 4:0] n8b5d4e06;
    wire [ 4:0] nf8924a13;
    wire [15:0] n77397023;
    wire [31:0] n475b6c67;               // GRF 读出的值
    wire [31:0] n2d81a697;
    wire [31:0] rd1_d_fwd;           // 转发后的值：D 级比较、跳转、送进 co_decode_execute_reg 都用它
    wire [31:0] rd2_d_fwd;
    wire [ 3:0] nf306af00;             // 特殊指令编号，气泡为 0
    wire [ 3:0] n2fbb1fe2;
    wire [ 3:0] nac40730c;
    wire [ 1:0] nc622cfcd;
    wire [ 1:0] n3e679472;
    wire        nc3e0f8f4;
    wire [31:0] n43a42f7a;
    wire [31:0] nb926ddcf;          // pc_d + 4 + sext(imm) << 2
    wire [31:0] ncee38340;          // {n43a42f7a[31:28], instr_index, 00}
    wire        nc7914627;          // branch_compare.v 比出来的跳不跳
    wire        ne1687bfe;            // 【钩】nef25a107 类最终跳不跳
    wire        n1b30d426;           // 【钩】1 = 作废延迟槽
    wire        n314fb874;              // 【钩】条件，随指令流到 E/M/W
    wire [31:0] nc501f0a8;               // 【钩】备用 32 位值，随指令流到 E/M/W
    wire [31:0] n7b74ab94;              // 【钩】第二个备用 32 位值，用法同 nda7325f4
    wire [ 4:0] n5ab449db;                // 【钩】第三读口读哪个寄存器，0 = 不用
    wire [ 1:0] n6a8c7426;           // 【钩】第三读口的 Tuse，不用填 na72c843d
    wire [31:0] nf06234ec;               // 第三读口读出的值
    wire [31:0] n2de45282;           // 转发后的值
    wire        nc1b5a36a;              // D 级是一条有效的 nc8e83c2d
    wire        nfd2914ce;
    wire [ 4:0] nb2299509;       // co_fetch_decode_reg 带来的
    wire [ 4:0] n5fe740d7;      // 加上 RI、n8e93ed7c
    wire [ 4:0] co_decode_exception;          // 【钩】

    // ---------------- E ----------------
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
    wire        na2aff1a2;           // co_decode_execute_reg 传来的 cond
    wire        ndd9fd3a9;              // 【钩】
    wire [31:0] n6f0d9d89;
    wire [31:0] na06ee127;               // 【钩】
    wire [31:0] nde71e8aa;
    wire [31:0] n7f6fad6f;              // 【钩】
    wire [ 4:0] n8ba0a2ed;                // 第三读口编号（随指令往下传）
    wire [31:0] na4a7b7b5;
    wire [31:0] n5accd007;
    wire [31:0] n07a5090b;       // co_execute_stage 算的结果
    wire [31:0] alu_out_e;           // 【钩】E 级最终结果（访存类就是地址）
    wire [31:0] n91f94392;                // 当前 n64f6d33a / n7891badf
    wire [31:0] n904c2213;
    wire        co_start_multiply_divide;
    wire        co_multiply_divide_busy;
    wire        n7f53869f;                // E 级这条是 mthi / mtlo（n64f6d33a/n7891badf 这一拍末才写进去）
    wire        n98ba4c39;
    wire [ 4:0] n6b1fbcba;
    wire        n43662c0a;            // 【钩】
    wire [ 4:0] nbf4fc623;          // 【钩】
    wire [ 4:0] ncf663439;      // 【钩】另一个可能的目的（只给暂停用），0 = 没有
    wire        nde2f6c43;  // 【钩】1 = 目的完全不知道，谁读都按"可能冲突"处理
    wire [31:0] n32bdf422;      // 默认候选 = nbf4fc623、ncf663439 两位；unknown = 1 时全 1
    wire [31:0] n3ed6183e;          // 【钩】追加候选：第 n14867eb4 位 = 1 表示还可能写 $n14867eb4（加在默认候选之上，默认全 0）
    wire [31:0] n49892969;      // 暂停查的 = 默认候选 | 追加候选
    wire        nb2caf28e;            // E 级是 mtc0（nc8e83c2d 要等它）
    wire        n3fa34b46;
    wire        n1eb2b2fa;
    wire        n056046d3;
    wire        n9703c8b1;
    wire [ 4:0] n52b8365e;
    wire [ 4:0] n4edd4a4e;      // 加上溢出、算地址溢出
    wire [ 4:0] co_execute_exception;          // 【钩】

    // ---------------- M ----------------
    wire [31:0] pc_m;
    wire [31:0] n6167a0d6;
    wire        valid_m;
    wire [ 4:0] nec15d27b;
    wire [ 4:0] n5b450cbf;
    wire [ 4:0] n3fccf331;
    wire [31:0] n916d5fa2;
    wire [31:0] n0802aaff;
    wire [31:0] n3d1b40dd;           // W → M 转发后的值
    wire [31:0] rd2_m_fwd;
    wire [31:0] n121d968c;
    wire [ 3:0] n57718a6a;
    wire [ 3:0] nb2efa750;
    wire [ 1:0] n9d0e7b70;
    wire [ 1:0] n9de069b8;
    wire        nc21bccee;
    wire        nc3d59822;              // 【钩】
    wire [31:0] n88d5f4c3;
    wire [31:0] nad61e8a7;               // 【钩】
    wire [31:0] n31c76d9f;
    wire [31:0] n4a0289d0;              // 【钩】
    wire [ 4:0] n9499db09;
    wire [31:0] n38c3c28b;
    wire [31:0] nbdebc55a;           // W → M 转发后的值
    wire        ndb810f4f;         // co_instruction_control 的 ne4d3bcce（未门控）
    wire [ 3:0] nce784911;
    wire        nb67f7540;         // 带 n5bfff5ec 的默认写使能
    wire        naaff3b19;             // 【钩】最终写使能
    wire [31:0] dm_addr_m;           // 【钩】访存地址，默认 n121d968c
    wire [31:0] ned05c42b;          // 【钩】要存的原值（未挪位），默认 rd2_m_fwd
    wire [ 3:0] n2c02efa5;
    wire [ 3:0] n8d4dd041;         // 【钩】最终字节使能
    wire [31:0] dm_rdata_m_raw;      // 内存读数，mfc0 时换成 CP0 读数
    wire [31:0] ne4fe0bc8;          // 【钩】最终读数（存进 co_memory_writeback_reg）；外部整字是 m_data_rdata
    wire        ne521c700;
    wire [ 4:0] nf1d50be7;
    wire [31:0] nf949c00b;
    wire        ndca41fe4;            // 【钩】
    wire [ 4:0] ndf558811;          // 【钩】
    wire [31:0] nfb6889fa;         // 【钩】（Tnew 到 0 才会被转发）
    wire [ 4:0] n4d5f9c09;      // 【钩】
    wire        n8268124d;  // 【钩】
    wire [31:0] n9ea54456;
    wire [31:0] n346d0e50;          // 【钩】
    wire [31:0] n2c44879f;
    wire        n11d169fb;
    wire        nbbf2ae36;
    wire [31:0] n7c052b65;         // co_memory_access_stage 挑选扩展后的读数
    wire        n833d7db0;            // mtc0
    wire        nc4f08738;            // mfc0
    wire        n9a546ec0;
    wire [31:0] n1de9bc5f;
    wire [31:0] nbc803478;
    wire        co_exception_request;                 // CP0：这一拍受理异常 / 中断
    wire        n81c653af;
    wire        na8e7e7a2;
    wire        nf923c223;
    wire [ 4:0] nb07c0a9f;
    wire [ 4:0] n37c37a77;      // 加上访存地址错
    wire [ 4:0] co_memory_exception;          // 【钩】送进 CP0

    // ---------------- W ----------------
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
    wire        n11981a78;              // 【钩】
    wire [31:0] nfb98488f;
    wire [31:0] n697a1c41;               // 【钩】
    wire [31:0] n528dace4;
    wire [31:0] n4062bbd5;              // 【钩】
    wire [ 4:0] n589907bb;
    wire [31:0] n69cb209f;
    wire        n77d57a7c;
    wire [ 4:0] n2b54e9bc;
    wire [31:0] n1a0071ae;
    wire        grf_we_w;            // 【钩】W → GRF 写口
    wire [ 4:0] grf_addr_w;          // 【钩】
    wire [31:0] grf_wdata_w;         // 【钩】

    // ---------------- CP0 扩展（第五题用） ----------------
    wire        co_memory_stage_commit;            // M 级这条真做完了：不是气泡，也没被异常 / 中断取消。新状态都用它当写条件
    wire        n2659bd03;         // 默认受理中断条件：IE = 1、EXL = 0、有 IM 允许的 n33832c30 挂起
    wire        co_interrupt_request;             // 【钩】这一拍受理的是中断（co_exception_request = 1 且 co_interrupt_request = 0 就是异常）
    wire        n6d84aa8c;            // 【钩】这一拍受理异常（默认 EXL = 0 且 M 级标签非 0）；co_exception_request = co_interrupt_request || n6d84aa8c
    wire        n49c231ab;             // 这一拍受理的是异常（= co_exception_request && !co_interrupt_request，不含中断）
    wire [ 4:0] n0bebab03;            // 【钩】这一次受理写进 Cause[6:2] 的 ExcCode：中断 0，异常 co_memory_exception（co_exception_request = 1 时才有意义）
    wire [ 5:0] n33832c30;           // 【钩】送进 CP0 的 6 位中断向量（Cause.IP 每拍跟它），默认 co_interrupt_lines
    wire [31:0] nbd782a0d;              // 【钩】受理时 SR 的新值，默认 n79752305 | 2（置 EXL）
    wire [31:0] n29b3950c;             // 【钩】受理时 EPC 的新值，默认 nf923c223 ? pc_m - 4 : pc_m
    wire        naab4e9e7;              // 【钩】受理时 Cause[31]（BD）的新值，默认 nf923c223
    wire [31:0] ndc96d1d6;            // 【钩】mtc0 写 SR 时哪些位能写，默认 32'h0000fc03
    wire [31:0] nb3492c1c;         // 【钩】mtc0 写 Cause 时哪些位能写，默认 0（写不进）
    wire [31:0] n57265414;           // 【钩】mtc0 写 EPC 时哪些位能写，默认全 1
    wire [31:0] n168bb0be;            // 这一拍 IP 更新后的 Cause（= {n0839befa[31:16], n33832c30, n0839befa[9:0]}）
    wire [31:0] n88010d4d, nfbfbf42a, n898130e0;            // 不受理时下一拍的 SR / Cause / EPC（M 级那条的 mtc0、nc8e83c2d 已算进去）
    wire [31:0] n58f835e1, n47c5a6fb, n94f2d89e;      // 真正的下一拍值（受理时换成 nbd782a0d 等），送进 co_exception_registers
    wire [31:0] co_exception_vector;           // 【钩】受理时 PC 跳到哪，默认 0x4180
    wire [31:0] n79752305;              // SR 当前值（IE = n79752305[0]，IM = n79752305[15:10]）
    wire [31:0] n0839befa;           // Cause 当前值
    wire [31:0] n986f28e5, nab3bbcdd, na2eb6409;   // E 级这条执行前 SR / Cause / EPC 的值（M 级那条这拍的写已算进去，直接用）
    wire [31:0] n0927d660, n767ef48b, n9f8633be;   // D 级这条执行前的值（= _e 再算上 E 级 nc8e83c2d 对 SR 的作用；E 级 mtc0 不算，要 nca93cb37）
    wire        n156059fd;                 // SR[1] 当前值
    wire        nb36c9c43;               // M 级这条执行时的 EXL（= n156059fd，前面的指令都已生效）
    wire        n9cfb97df;               // E 级这条执行时的 EXL（= n986f28e5[1]，M 级的 nc8e83c2d / mtc0 SR 已经算进去，不用等）
    wire        n7f88c5cf;               // D 级这条执行时的 EXL（= n0927d660[1]，E 级的 nc8e83c2d 已算进去；E 级有 mtc0 写 SR 时不准，要 nca93cb37）
    wire        nb7f92546;              // E 级是一条有效的 nc8e83c2d
    wire        n4f7a263f;            // co_instruction_control：E 级是 mfc0（没带 n5bfff5ec）
    wire        n15443d51;          // co_instruction_control：E 级是 nc8e83c2d（没带 n5bfff5ec）
    wire        n654c7b33, n04cdab88;      // E 级是一条有效的 mfc0 / mtc0（访问几号看 nc95b499a）
    wire        nc53e030e, n37749db8;      // M 级是一条有效的 mfc0 / mtc0（访问几号看 n3fccf331）
    wire        co_return_from_exception;         // 【钩】D 级的 nc8e83c2d 跳不跳 EPC（默认跳；不跳就当 nop 往下走，F 级那条也不作废）
    wire [ 4:0] n7bf0362e;          // E 级正在 mtc0 写几号 CP0 寄存器，0 = 没有
    wire [ 4:0] n4ab5edc0;          // M 级正在 mtc0 写几号，0 = 没有
    wire [31:0] n34e88403;            // 这次访存覆盖的第一个字节地址（= dm_addr_m）
    wire [31:0] n640a86b4;            // 最后一个字节地址：lw/sw +3，lh/sh +1，lb/sb +0
    wire        n2756bd93;            // 【钩】E 级这条能不能启动乘除 / 写 n64f6d33a、n7891badf（默认：本条没带异常）
    reg  [31:0] n7e8e28cc, n51a716cd, n6c4e6933, n73a17af7, n1d0bb700, nd841dcbd;   // 扩展寄存器的值，CPU 各级都能直接读
    wire [ 4:0] n4c79d38e, n3f9d6893, nb6407f91, ncfa420a2, nec3fa704, n214bc124;               // 【钩】编号，0 = mfc0/mtc0 看不见
    wire        n3ca907a1, n350b1a63, n7ae24217, na275bcd1, n59c95a8f, n3d7e04a1;                     // 【钩】这一拍写不写
    wire [31:0] n52269c28, nb82f2b9f, nff770df0, n8f1eae92, nd94908ea, nf482c9ea;   // 【钩】写什么
    wire [31:0] n476f16b7, n271cb564, n892ea5bb, ne4ef1fad, nb960753a, nb1a501f5;               // 【钩】复位值
    wire        n9f790b1a, n72979120, n2c1f2d37, n6e275d8e, n445eb81d, n875a77d0;   // mtc0 写到了它（已含 co_memory_stage_commit）
    wire [31:0] nc199220e, n70fd5162, n81c2d86f, n86114411, n04fb85ce, n6be41ee3;   // E 级这条执行前 cxN 的值（M 级那条这拍的写已算进去，直接用）
    wire [31:0] n8617cd8d, nf271b856, na41912a9, nf0dc09f0, n3cb8e08c, n5ca2e90c;   // D 级这条执行前 cxN 的值（= cxN_e；E 级有会改它的指令时不准，要 nca93cb37）
    wire        n124de0c9;            // M 级 mfc0 读的是某个扩展寄存器
    wire [31:0] na383265f;          // 它的值

    // ============================================================
    // 暂停
    // ============================================================
    // E/M 两级的写者 "可能写我要读的寄存器"且数还没出来（Tnew > Tuse）就停。
    // 可能写 = grf_addr_x、grf_alt_addr_x，或 grf_addr_unknown_x = 1（默认候选 grf_cand_x_raw），再并上追加候选 grf_cand_x。W 级 Tnew 恒为 0，不用查。
    // 读者有三路：nf753be3e、nf9360140、第三读口 r3（平时是 $0，不会停）。
    wire stall;
    wire n71118723, n06fa7643, n0d05d797, n795a16a0, n40664067, n280b5246;
    wire n34291b8e;
    wire ne98c57b7;
    wire nca93cb37;                // 【钩】额外暂停条件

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
    // 读写 n64f6d33a/n7891badf 的指令：乘除正在算（n0b2846bc）或这一拍刚启动（n974274df）都要等
    assign n34291b8e  = nc3e0f8f4 && (co_multiply_divide_busy || co_start_multiply_divide);
    assign n7f53869f       = valid_e && n6abf30d2[31:26] == `na9cf55f3 && (n6abf30d2[5:0] == `n340db49b || n6abf30d2[5:0] == `ne4d4d586);
    // nc8e83c2d 在 D 级读 EPC，E/M 级的 mtc0 还没写进去
    assign ne98c57b7 = nc1b5a36a && ((nb2caf28e && valid_e) || (n833d7db0 && valid_m));
    assign stall = n71118723 || n06fa7643 || n0d05d797 || n795a16a0 || n40664067 || n280b5246 || n34291b8e || ne98c57b7 || nca93cb37;

    // ============================================================
    // 对外端口
    // ============================================================
    assign i_inst_addr   = co_fetch_pc;
    assign co_fetch_instruction       = na9232ff2 ? 32'h0 : i_inst_rdata;   // 坏地址取回的当 nop
    assign m_data_addr   = dm_addr_m;
    assign m_data_byteen = co_exception_request ? 4'h0 : n8d4dd041;       // 被打断的这条不写内存
    assign m_inst_addr   = pc_m;
    assign w_grf_we      = grf_we_w;
    assign w_grf_addr    = grf_addr_w;
    assign w_grf_wdata   = grf_wdata_w;
    assign w_inst_addr   = pc_w;
    assign macroscopic_pc = pc_m;

    // ============================================================
    // F
    // ============================================================
    // 跳转都在 D 级决定，目标用 D 级指令自己的 co_current_pc；不跳就是 F 级顺序 +4。
    assign co_default_next_pc = (co_return_from_exception)                         ? nbc803478
                   : (n2fbb1fe2 == `nef25a107 && ne1687bfe) ? nb926ddcf
                   : (n2fbb1fe2 == `ne9c2fc4d)                 ? rd1_d_fwd
                   : (n2fbb1fe2 == `nc8192842)                ? ncee38340
                   :                                         co_fetch_pc + 4;
    assign n4a7c0772 = ~(n1b30d426 || co_return_from_exception);             // nc8e83c2d 没有延迟槽
    assign na9232ff2   = co_fetch_pc[1:0] != 0 || co_fetch_pc < 32'b11000000000000 || co_fetch_pc > 32'b110111111111100;
    assign co_fetch_exception = na9232ff2 ? `nff80395d : `n43388dbf;
    assign nb49d8532       = n03331e61;

    co_fetch_stage n57fe6dfe (
        .clk (clk),
        .reset (reset),
        .n56af16b8 (~stall || co_exception_request),
        .co_next_pc (co_exception_request ? co_exception_vector : co_next_pc),
        .co_fetch_pc (co_fetch_pc)
    );

    // 作废的这条（气泡）带下一条要取的地址、bd = 0：它流到 M 级时，宏观 PC / EPC 是真正下一条
    co_fetch_decode_reg nce565d9d (
        .clk (clk),
        .reset (reset),
        .nda53e9ed (co_exception_request),
        .n56af16b8 (~stall),
        .co_fetch_pc (n4a7c0772 ? co_fetch_pc : co_next_pc),
        .co_fetch_instruction (co_fetch_instruction),
        .n4a7c0772 (n4a7c0772),
        .co_fetch_exception (co_fetch_exception),
        .nb49d8532 (n4a7c0772 & nb49d8532),
        .pc_d (pc_d),
        .n25d0323f (n25d0323f),
        .valid_d (valid_d),
        .co_decode_exception (nb2299509),
        .nfd2914ce (nfd2914ce)
    );

    // ============================================================
    // D
    // ============================================================
    assign nf8924a13       = n25d0323f[15:11];
    assign n77397023    = n25d0323f[15:0];
    assign n43a42f7a      = pc_d + 4;
    assign nb926ddcf = n43a42f7a + {{14{n77397023[15]}}, n77397023, 2'h0};
    assign ncee38340 = {n43a42f7a[31:28], n25d0323f[25:0], 2'h0};

    co_decode_stage nad3a6944 (
        .clk (clk),
        .reset (reset),
        .n25d0323f (n25d0323f),
        .valid_d (valid_d),
        .grf_we_w (grf_we_w),
        .grf_addr_w (grf_addr_w),
        .grf_wdata_w (grf_wdata_w),
        .nbc5be4a5 (nbc5be4a5),
        .n8b5d4e06 (n8b5d4e06),
        .n475b6c67 (n475b6c67),
        .n2d81a697 (n2d81a697),
        .n5ab449db (n5ab449db),
        .nf06234ec (nf06234ec),
        .n2fbb1fe2 (n2fbb1fe2),
        .nac40730c (nac40730c),
        .nc622cfcd (nc622cfcd),
        .n3e679472 (n3e679472),
        .nc3e0f8f4 (nc3e0f8f4),
        .nf306af00 (nf306af00),
        .nc1b5a36a (nc1b5a36a),
        .nb2299509 (nb2299509),
        .n5fe740d7 (n5fe740d7)
    );

    // 转发 M/W → D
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

    co_branch_compare nc7a73449 (
        .n8d136a39 (rd1_d_fwd),
        .nbab5f49f (rd2_d_fwd),
        .n9f5e0262 (nac40730c),
        .n6a4d17f5 (nc7914627)
    );

    // 受理异常时全清；暂停时往 E 塞气泡（气泡保留 D 级这条的 co_current_pc、bd）
    co_decode_execute_reg n3011f036 (
        .clk (clk),
        .reset (reset),
        .nda53e9ed (co_exception_request),
        .nfdf6c0de (stall),
        .n56af16b8 (1'h1),
        .pc_d (pc_d),
        .n25d0323f (n25d0323f),
        .valid_d (valid_d),
        .n475b6c67 (rd1_d_fwd),
        .n2d81a697 (rd2_d_fwd),
        .n314fb874 (n314fb874),
        .nc501f0a8 (nc501f0a8),
        .n7b74ab94 (n7b74ab94),
        .n5ab449db (n5ab449db),
        .nf06234ec (n2de45282),
        .co_decode_exception (co_decode_exception),
        .nfd2914ce (nfd2914ce),
        .pc_e (pc_e),
        .n6abf30d2 (n6abf30d2),
        .valid_e (valid_e),
        .n3c627373 (n3c627373),
        .nd8f32d0b (nd8f32d0b),
        .ndd9fd3a9 (na2aff1a2),
        .n8ba0a2ed (n8ba0a2ed),
        .na4a7b7b5 (na4a7b7b5),
        .na06ee127 (n6f0d9d89),
        .n7f6fad6f (nde71e8aa),
        .co_execute_exception (n52b8365e),
        .n9703c8b1 (n9703c8b1)
    );

    // ============================================================
    // E
    // ============================================================
    assign n6653c22d = n6abf30d2[25:21];
    assign n166e3e8c = n6abf30d2[20:16];
    assign nc95b499a = n6abf30d2[15:11];

    co_instruction_control n72daaeab (
        .co_instruction_word (n6abf30d2),
        .n77a3b941 (na09f7670),
        .n15c5e2c7 (nb2caf28e),
        .na23a4d0c (n4f7a263f),
        .nc8e83c2d (n15443d51),
        .n335aaba7 (n4d9ad01f)
    );
    assign n7e8c2c67 = valid_e ? n4d9ad01f : 4'b0;

    // 转发 M/W → E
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

    co_execute_stage n5fd7e099 (
        .clk (clk),
        .reset (reset),
        .n6abf30d2 (n6abf30d2),
        .valid_e (valid_e && !co_exception_request),   // 要被清掉的这条不启动乘除
        .nbc8ac99e (n2756bd93),          // 【钩】带着异常的这条也不启动
        .n3c627373 (rd1_e_fwd),
        .nd8f32d0b (rd2_e_fwd),
        .alu_out_e (n07a5090b),
        .n91f94392 (n91f94392),
        .n904c2213 (n904c2213),
        .co_start_multiply_divide (co_start_multiply_divide),
        .co_multiply_divide_busy (co_multiply_divide_busy),
        .n3fa34b46 (n3fa34b46),
        .n1eb2b2fa (n1eb2b2fa),
        .n056046d3 (n056046d3)
    );

    assign n4edd4a4e = (!valid_e)            ? `n43388dbf
                          : (n52b8365e != 0)  ? n52b8365e
                          : (n3fa34b46)                ? `n0b75d226
                          : (n1eb2b2fa)              ? `nff80395d
                          : (n056046d3)              ? `n9c078ce5
                          :                         `n43388dbf;

    // E 级只要 "写不写、写谁 "给暂停用；数还没出来，数据端口接 0
    co_writeback_stage n80ecdfb3 (
        .n5bfff5ec (valid_e),
        .co_instruction_word (n6abf30d2),
        .co_current_pc (pc_e),
        .n3fe2aa28 (32'h0),
        .n91915401 (32'h0),
        .n87ae0e8b (32'h0),
        .n3a65072b (32'h0),
        .nda7325f4 (32'h0),
        .nf34887fe (n98ba4c39),
        .n1050919f (n6b1fbcba),
        .nab546a0b ()
    );

    co_execute_memory_reg n9b699068 (
        .clk (clk),
        .reset (reset),
        .nda53e9ed (co_exception_request),
        .n56af16b8 (1'h1),
        .pc_e (pc_e),
        .n6abf30d2 (n6abf30d2),
        .valid_e (valid_e),
        .alu_out_e (alu_out_e),
        .n3c627373 (rd1_e_fwd),
        .nd8f32d0b (rd2_e_fwd),
        .ndd9fd3a9 (ndd9fd3a9),
        .na06ee127 (na06ee127),
        .n7f6fad6f (n7f6fad6f),
        .n8ba0a2ed (n8ba0a2ed),
        .na4a7b7b5 (n5accd007),
        .co_execute_exception (co_execute_exception),
        .n9703c8b1 (n9703c8b1),
        .pc_m (pc_m),
        .n6167a0d6 (n6167a0d6),
        .valid_m (valid_m),
        .n121d968c (n121d968c),
        .n916d5fa2 (n916d5fa2),
        .n0802aaff (n0802aaff),
        .nc3d59822 (nc21bccee),
        .n9499db09 (n9499db09),
        .n38c3c28b (n38c3c28b),
        .nad61e8a7 (n88d5f4c3),
        .n4a0289d0 (n31c76d9f),
        .co_memory_exception (nb07c0a9f),
        .nf923c223 (nf923c223)
    );

    // ============================================================
    // M
    // ============================================================
    assign nec15d27b = n6167a0d6[25:21];
    assign n5b450cbf = n6167a0d6[20:16];
    assign n3fccf331 = n6167a0d6[15:11];

    co_instruction_control nedfcae3a (
        .co_instruction_word (n6167a0d6),
        .n77a3b941 (n9d0e7b70),
        .ne4d3bcce (ndb810f4f),
        .nc6078ac6 (nce784911),
        .na7cd0917 (n11d169fb),
        .n7fae989b (nbbf2ae36),
        .n15c5e2c7 (n833d7db0),
        .na23a4d0c (nc4f08738),
        .nc8e83c2d (n9a546ec0),
        .n335aaba7 (n57718a6a)
    );
    assign nb2efa750     = valid_m ? n57718a6a : 4'b0;
    assign n9de069b8      = (n9d0e7b70 == 0) ? 2'b0 : n9d0e7b70 - 2'b1;   // 过了一拍，少 1
    assign nb67f7540 = valid_m & ndb810f4f;

    // 转发 W → M：两路都修正，存储、M 级比较、送进 co_memory_writeback_reg 都用 _fwd
    assign n3d1b40dd = (nec15d27b == 0)                      ? 32'h0
                     : (nec15d27b == grf_addr_w && grf_we_w) ? grf_wdata_w
                     :                                    n916d5fa2;
    assign rd2_m_fwd = (n5b450cbf == 0)                      ? 32'h0
                     : (n5b450cbf == grf_addr_w && grf_we_w) ? grf_wdata_w
                     :                                    n0802aaff;
    assign nbdebc55a = (n9499db09 == 0)                      ? 32'h0
                     : (n9499db09 == grf_addr_w && grf_we_w) ? grf_wdata_w
                     :                                    n38c3c28b;

    co_memory_access_stage n78de947d (
        .n84d712ed (dm_addr_m),
        .nc6078ac6 (nce784911),
        .n4221d5c8 (naaff3b19),
        .n8d8211b7 (ned05c42b),
        .n22439553 (m_data_rdata),
        .na7cd0917 (n11d169fb),
        .n7fae989b (nbbf2ae36),
        .ne6edb3e7 (n2c02efa5),
        .nadeac87d (m_data_wdata),
        .n7fddba30 (n7c052b65),
        .n7b7c075b (n81c653af),
        .n0c2f9eed (na8e7e7a2)
    );

    assign n37c37a77 = (!valid_m)            ? `n43388dbf
                          : (nb07c0a9f != 0)  ? nb07c0a9f
                          : (n81c653af)              ? `nff80395d
                          : (na8e7e7a2)              ? `n9c078ce5
                          :                         `n43388dbf;

    // ---------------- CP0 SR / Cause / EPC 的更新（钩子在文件末尾 "CP0 老寄存器与受理 "） ----------------
    // 受理：中断 co_interrupt_request 或异常 n6d84aa8c。优先级 co_exception_request > mtc0 写 > nc8e83c2d；Cause.IP 每拍跟 n33832c30。
    // mtc0 写：新值 = (写的值 & 掩码) | (旧值 & ~掩码)；Cause 的 "旧值 "是 IP 已更新的 n168bb0be，掩码盖住 IP 时写的值赢。
    assign n2659bd03 = n79752305[0] && !n79752305[1] && ((n79752305[15:10] & n33832c30) != 0);
    assign co_exception_request         = co_interrupt_request || n6d84aa8c;
    assign n168bb0be    = {n0839befa[31:16], n33832c30, n0839befa[9:0]};
    assign n88010d4d    = (n4ab5edc0 == 5'b1100) ? ((rd2_m_fwd & ndc96d1d6) | (n79752305 & ~ndc96d1d6))
                   : (n9a546ec0 && valid_m)   ? n158fe25a(n79752305)
                   :                         n79752305;
    assign nfbfbf42a = (n4ab5edc0 == 5'b1101) ? ((rd2_m_fwd & nb3492c1c) | (n168bb0be & ~nb3492c1c))
                   :                         n168bb0be;
    assign n898130e0   = (n4ab5edc0 == 5'b1110) ? ((rd2_m_fwd & n57265414) | (nbc803478 & ~n57265414))
                   :                         nbc803478;
    assign n58f835e1    = co_exception_request ? nbd782a0d : n88010d4d;
    assign n47c5a6fb = co_exception_request ? {naab4e9e7, n168bb0be[30:7], n0bebab03, n168bb0be[1:0]} : nfbfbf42a;
    assign n94f2d89e   = co_exception_request ? n29b3950c : n898130e0;

    // mfc0 的读数顶替内存读数（所以 mfc0 照 lw 走 n12ae953a）
    co_exception_registers n700bbe52 (
        .clk (clk),
        .reset (reset),
        .n84d712ed (n3fccf331),
        .n58f835e1 (n58f835e1),
        .n47c5a6fb (n47c5a6fb),
        .n94f2d89e (n94f2d89e),
        .n7fddba30 (n1de9bc5f),
        .n50a9ad71 (n79752305),
        .ncbbedf86 (n0839befa),
        .nbc803478 (nbc803478)
    );
    assign dm_rdata_m_raw = (nc4f08738 && n124de0c9) ? na383265f
                          : (nc4f08738)             ? n1de9bc5f
                          :                          n7c052b65;

    // ---------------- CP0 扩展寄存器 n7e8e28cc～nd841dcbd（钩子在文件末尾） ----------------
    // 默认编号都是 0：mfc0 读不到、mtc0 写不进、永远是复位值，和没有一样。
    assign co_memory_stage_commit   = valid_m && !co_exception_request;
    assign n7bf0362e = (valid_e && nb2caf28e) ? nc95b499a : 5'b0;
    assign n4ab5edc0 = (valid_m && n833d7db0) ? n3fccf331 : 5'b0;
    assign n49c231ab    = co_exception_request && !co_interrupt_request;
    assign n156059fd        = n79752305[1];
    assign nb36c9c43      = n156059fd;
    // E 级这条执行时，M 级那条已经生效：n986f28e5 / nab3bbcdd / na2eb6409 = 不受理时下一拍的值（nc8e83c2d、mtc0 按掩码写、Cause.IP 更新都算进去；
    // M 级被受理打断时 E 级也被清掉，不用管）
    assign n986f28e5       = n88010d4d;
    assign nab3bbcdd    = nfbfbf42a;
    assign na2eb6409      = n898130e0;
    // D 级：再算上 E 级有效 nc8e83c2d 对 SR 的作用；E 级 mtc0 写的值还没到（Tuse 在 M），D 级用时要自己写 nca93cb37 等它到 M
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

    assign n9f790b1a = co_memory_stage_commit && n833d7db0 && n4c79d38e != 0 && n3fccf331 == n4c79d38e;
    assign n72979120 = co_memory_stage_commit && n833d7db0 && n3f9d6893 != 0 && n3fccf331 == n3f9d6893;
    assign n2c1f2d37 = co_memory_stage_commit && n833d7db0 && nb6407f91 != 0 && n3fccf331 == nb6407f91;
    assign n6e275d8e = co_memory_stage_commit && n833d7db0 && ncfa420a2 != 0 && n3fccf331 == ncfa420a2;
    assign n445eb81d = co_memory_stage_commit && n833d7db0 && nec3fa704 != 0 && n3fccf331 == nec3fa704;
    assign n875a77d0 = co_memory_stage_commit && n833d7db0 && n214bc124 != 0 && n3fccf331 == n214bc124;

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

    // E 级看到的 cxN = M 级那条这一拍写完后的值：cxN_we / cxN_wdata 就是 "M 级这条要不要写、写成什么 "，
    // 所以 mtc0 和硬件的改动（计数、减 1……）都自动算进去。M 级那条被受理打断时 E 级也被清掉，不用管。
    // 注意 cxN_we / cxN_wdata 只能用 M 级的信号，不能反过来用 cxN_e（会成环）。
    assign nc199220e = n3ca907a1 ? n52269c28 : n7e8e28cc;
    assign n70fd5162 = n350b1a63 ? nb82f2b9f : n51a716cd;
    assign n81c2d86f = n7ae24217 ? nff770df0 : n6c4e6933;
    assign n86114411 = na275bcd1 ? n8f1eae92 : n73a17af7;
    assign n04fb85ce = n59c95a8f ? nd94908ea : n1d0bb700;
    assign n6be41ee3 = n3d7e04a1 ? nf482c9ea : nd841dcbd;

    // D 级看到的 cxN = cxN_e：只差 E 级那条（它的 mtc0、硬件改动下一拍到 M 才算进去），E 级有会改它的指令要自己写 nca93cb37。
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

    // M 级写回信息给转发用；na7cd0917 在 M 级还没出数（Tnew 没到 0，不会被转发），读数接 0
    co_writeback_stage n946958f2 (
        .n5bfff5ec (valid_m),
        .co_instruction_word (n6167a0d6),
        .co_current_pc (pc_m),
        .n3fe2aa28 (n3d1b40dd),
        .n91915401 (rd2_m_fwd),
        .n87ae0e8b (n121d968c),
        .n3a65072b (32'h0),
        .nda7325f4 (nad61e8a7),
        .nf34887fe (ne521c700),
        .n1050919f (nf1d50be7),
        .nab546a0b (nf949c00b)
    );

    co_memory_writeback_reg n4d19f722 (
        .clk (clk),
        .reset (reset),
        .nda53e9ed (co_exception_request),
        .n56af16b8 (1'h1),
        .pc_m (pc_m),
        .n6167a0d6 (n6167a0d6),
        .valid_m (valid_m),
        .n121d968c (n121d968c),
        .ne4fe0bc8 (ne4fe0bc8),
        .n916d5fa2 (n3d1b40dd),
        .n0802aaff (rd2_m_fwd),
        .nc3d59822 (nc3d59822),
        .nad61e8a7 (nad61e8a7),
        .n4a0289d0 (n4a0289d0),
        .n9499db09 (n9499db09),
        .n38c3c28b (nbdebc55a),
        .pc_w (pc_w),
        .n06d454fa (n06d454fa),
        .valid_w (valid_w),
        .n5ff573ad (n5ff573ad),
        .ne3782c6c (ne3782c6c),
        .n7d210ed8 (n7d210ed8),
        .n00cd9cf1 (n00cd9cf1),
        .n11981a78 (n897f0636),
        .n589907bb (n589907bb),
        .n69cb209f (n69cb209f),
        .n697a1c41 (nfb98488f),
        .n4062bbd5 (n528dace4)
    );

    // ============================================================
    // W
    // ============================================================
    assign ned958907 = n06d454fa[25:21];
    assign n6fb28316 = n06d454fa[20:16];
    assign n5a55e196 = n06d454fa[15:11];

    co_instruction_control n794bcefe (
        .co_instruction_word (n06d454fa),
        .n335aaba7 (ne16c64ac)
    );
    assign n6ebf5bfd = valid_w ? ne16c64ac : 4'b0;

    co_writeback_stage nc26ba342 (
        .n5bfff5ec (valid_w),
        .co_instruction_word (n06d454fa),
        .co_current_pc (pc_w),
        .n3fe2aa28 (n7d210ed8),
        .n91915401 (n00cd9cf1),
        .n87ae0e8b (n5ff573ad),
        .n3a65072b (ne3782c6c),
        .nda7325f4 (n697a1c41),
        .nf34887fe (n77d57a7c),
        .n1050919f (n2b54e9bc),
        .nab546a0b (n1a0071ae)
    );

    // ============================================================
    // 考场加指令区
    // ============================================================
    // 每个钩子一行，默认值 = 普通指令的行为。新指令在 instruction_control.v 编了 n335aaba7 后，
    // 只改需要的那几行：  钩子 = (itype_x == N) ? 新行为 : 默认;
    //
    // 能用的数（n5f49879c = d/e/m/w）：
    //   rd1_x_fwd / rd2_x_fwd   D/E/M 级 nf753be3e、nf9360140 的最新值（W 级是 n7d210ed8 / n00cd9cf1）
    //   alu_out_e/m/w           E 级结果；n91f94392 / n904c2213 当前 n64f6d33a、n7891badf
    //   n7f53869f                    E 级是 mthi / mtlo。新指令在 D 级就读 n91f94392 / n904c2213 时：nca93cb37 = (nf306af00 == N) && n7f53869f;（co_instruction_control 里登记 n6e2a25b5）
    //   ne4fe0bc8/w            处理后的读数；m_data_rdata 是 M 级外部读出的整字
    //   rs_x rt_x rd_x n77397023 pc_x n43a42f7a nb926ddcf ncee38340 nc7914627
    //   cond_x / tmp_x          自己定义的条件 / 32 位值，在哪级算好就从哪级往后带
    //   tmp2_x                  第二个 32 位值，用法同 tmp_x（比如一个放编号、一个放算出来的数）；没有写回选项，要写回用 grf_wdata_w
    //   r3_x  rd3_x_fwd         第三读口：D 级填 n5ab449db / n6a8c7426，之后各级 nf06234ec/e/m_fwd 是它的最新值（W 级 n69cb209f）
    //   exc_code_x_raw          本级合成的异常标签（前面级的优先）；新异常：
    //                           exc_code_x = (exc_code_x_raw == 0 && 条件) ? `EXC_XXX : exc_code_x_raw
    //   exc_code_x_in           前一级带来的标签（D 级的 nb2299509 就是取指 AdEL）
    //   ---- 第五题（CP0 扩展）常用 ----
    //   n7e8e28cc～nd841dcbd                扩展寄存器现在的值 = M 级这条执行前的值（编号、写法在下面 "CP0 扩展寄存器 "一节）
    //   cxN_e                   E 级这条执行前 cxN 的值（M 级那条这拍的写已算进去，mtc0、硬件改动都算），直接用
    //   cxN_d                   D 级这条执行前 cxN 的值（= cxN_e）；E 级有会改它的指令要暂停：nca93cb37 = (用到它的条件) && n7bf0362e == 5'd18
    //   co_memory_stage_commit                M 级这条真做完了（不是气泡、没被异常 / 中断取消）；改任何新状态都要 && 它
    //   co_exception_request / co_interrupt_request / n49c231ab 这一拍受理（异常或中断）/ 受理的是中断 / 受理的是异常（计数类题直接用）
    //   n0bebab03                这一次受理写进 Cause 的码：中断 0，异常 co_memory_exception（它本身也是钩子）
    //   n2659bd03             默认的中断受理条件（IE && !EXL && IM 允许的 n33832c30 挂起），改 co_interrupt_request 时可以在它上面并
    //   n7f88c5cf / n9cfb97df / nb36c9c43   这一级这条执行时在不在 EXL（1 = 内核态 / 处理程序里，0 = 用户态）
    //                           前面的 mtc0 SR、nc8e83c2d 都已算进去，直接用；只有一处要等：
    //                           D 级用 n7f88c5cf 时，E 级有 mtc0 写 SR 要暂停：nca93cb37 = (用到 n7f88c5cf 的条件) && n7bf0362e == 5'd12
    //   n986f28e5 nab3bbcdd na2eb6409      E 级这条执行前 SR / Cause / EPC 的值（M 级那条的 nc8e83c2d、按掩码的 mtc0、Cause.IP 更新都算进去），直接用
    //   n0927d660 n767ef48b n9f8633be      D 级这条执行前的值（= _e 再算上 E 级 nc8e83c2d 对 SR 的作用）；E 级 mtc0 写的不算：
    //                           D 级用时 nca93cb37 = (用到它的条件) && n7bf0362e == 5'd12（13、14 同理）
    //   n156059fd                     SR[1] 现在的值（= nb36c9c43）；n79752305 / n0839befa / nbc803478 是 SR、Cause、EPC 现在的值
    //   n168bb0be                这一拍 IP 更新后的 Cause（受理、mtc0 都在它上面改）
    //   SR / Cause / EPC 的钩子（"CP0 老寄存器与受理 "一节）：n33832c30 co_interrupt_request n6d84aa8c nbd782a0d n29b3950c naab4e9e7 n0bebab03
    //                           ndc96d1d6 nb3492c1c n57265414 n03331e61，nc8e83c2d 时 SR 新值是 function n158fe25a
    //   nc1b5a36a / nb7f92546         D / E 级是一条有效的 nc8e83c2d；n9a546ec0 没带 n5bfff5ec（n9a546ec0 && co_memory_stage_commit = 这条 nc8e83c2d 真执行了）
    //   n654c7b33 n04cdab88 nc53e030e n37749db8   E / M 级是一条有效的 mfc0 / mtc0（已带 n5bfff5ec），访问几号看 nc95b499a / n3fccf331
    //   n833d7db0 nc4f08738       M 级是 mtc0 / mfc0（没带 n5bfff5ec）；mtc0 写的值是 rd2_m_fwd，编号是 n3fccf331
    //   n7bf0362e / n4ab5edc0 E / M 级正在 mtc0 写几号（0 = 没有），给 nca93cb37 用
    //   n11d169fb nbbf2ae36 nce784911  M 级是 na7cd0917 / n7fae989b、访存宽度（`nbd4c3a8d / `n1b3f7919 / `n939b05a9）
    //   n34e88403 / n640a86b4     这次访存覆盖的第一个 / 最后一个字节地址（只对 na7cd0917、n7fae989b 有意义）
    //   m_data_rdata            M 级外部读出的整字；n7fae989b 那一拍它就是写之前的旧值
    //   n279300ec(n5f49879c)                 n5f49879c 里 1 的个数（函数，写在本区最后）
    //
    // 新异常排在哪（同一级里，exc_code_x_raw 里已有本级的老异常）：
    //   排在本级老异常后面（默认）：exc_code_x = (exc_code_x_raw == 0 && 条件) ? 新码 : exc_code_x_raw
    //   压过本级老异常、让着前级： exc_code_x = (valid_x && exc_code_x_in == 0 && 条件) ? 新码 : exc_code_x_raw
    //   谁都压过：                 exc_code_x = (valid_x && 条件) ? 新码 : exc_code_x_raw
    //   例：IMWATCH 只让着取指 AdEL，D 级用第二种（nb2299509 就是取指 AdEL）。
    //   气泡也带着 co_current_pc（D 级的气泡连指令都是真的），条件里没有 itype_x 时（比如按 pc_x 判）一定要 && valid_x。
    //   带着异常的乘除指令默认不会启动乘除（n2756bd93），所以新异常要是可能落在乘除指令（mult/div/mthi/mtlo）上，
    //   就在 D / E 级判（用 n9cfb97df、cxN_e 这些已转发好的值）：M 级才判时它在 E 级已经改了 n64f6d33a/n7891badf，处理程序跳过它就露馅。
    //
    // 三条规矩：
    //   1. 条件在哪级确定，就从那级起每一级都用它（如 E 定 → E/M/W 的 grf_we_x 都改）。
    //   2. 目的在 W 之前定不下来，要把 "可能写谁"报给暂停（E、M 两级都要想；三种写法从简到繁）：
    //        两个候选     →  grf_alt_addr_x 填第二个（第一个就是 grf_addr_x）。例：nf9360140 或 $31 → ncf663439 = 5'd31
    //        完全不知道   →  grf_addr_unknown_x = 1（能对，但多停，卡周期的点会 TLE）
    //        三个以上候选 →  多出来的填进 grf_cand_x（grf_addr_x 那一位默认就在，不用写；只报真可能的）。
    //                        例：nf9360140 或 $0–$15 → 32'h0000ffff；编号 ≥ nf9360140 → ~32'b0 << n166e3e8c；偶数号 → 32'h55555555
    //   3. M 级能用读数做判断，不代表 na7cd0917 能提前转发；Tnew 照实填。
    // 题型速查见 "加指令接口.n429954f5"。

    // ---- D ----
    assign ne1687bfe    = nc7914627;
    assign n1b30d426   = 1'h0;
    assign co_next_pc         = co_default_next_pc;
    assign n314fb874      = 1'h0;
    assign nc501f0a8       = 32'h0;
    assign n7b74ab94      = 32'h0;
    assign nca93cb37 = 1'h0;
    assign n5ab449db        = 5'b0;
    assign n6a8c7426   = `na72c843d;
    assign co_decode_exception  = n5fe740d7;
    assign co_return_from_exception = nc1b5a36a;

    // ---- E ----
    // 【掩码速查】grf_cand_x 第 n14867eb4 位 = 1 表示可能写 $n14867eb4 —— 里面放的是 "位 "，不是寄存器编号：
    //   编号做 | 或 + 不等于把那几位置 1（20 | 21 = 21）；要置位就先写出几个 1，再左移到起始编号
    //   只有 $n             32'b1 << n
    //   $n 起连续 2/4/8 个  32'b11 << n / 32'hf << n / 32'hff << n
    //   $n 及以上           ~32'b0 << n
    //   $n 及以下           ~32'b0 >> (31 - n)
    //   零散几个            (32'b1 << n8d136a39) | (32'b1 << nbab5f49f)
    //   按 4 个一组对齐     起点 = {rt_x[4:2], 2'b00}（nf9360140 = $22 → $20，掩码 32'hf << 20 = 32'h00f00000）
    //   位宽常数            5 位最大 = 2^5 - 1 = 31（不是 15）；n 位全 1 直接写 {n{1'b1}}，别心算
    //   写完拿一个具体 nf9360140 手算一遍，或在 tb 里把 grf_cand_x 打印出来对
    assign ndd9fd3a9             = na2aff1a2;
    assign na06ee127              = n6f0d9d89;
    assign n7f6fad6f             = nde71e8aa;
    assign alu_out_e          = n07a5090b;
    assign n43662c0a           = n98ba4c39;
    assign nbf4fc623         = n6b1fbcba;
    assign ncf663439     = 5'b0;
    assign nde2f6c43 = 1'h0;
    assign n3ed6183e         = 32'h0;
    assign co_execute_exception         = n4edd4a4e;
    assign n2756bd93           = (co_execute_exception == `n43388dbf);   // 带着异常的这条不启动乘除、不写 n64f6d33a/n7891badf

    // ---- M ----
    assign nc3d59822             = nc21bccee;
    assign nad61e8a7              = n88d5f4c3;
    assign n4a0289d0             = n31c76d9f;
    assign dm_addr_m          = n121d968c;
    assign naaff3b19            = nb67f7540;
    assign ned05c42b         = rd2_m_fwd;
    assign n8d4dd041        = n2c02efa5;
    assign ne4fe0bc8         = dm_rdata_m_raw;      // 也能改 mfc0 读出值：新中断位要 mfc0 当拍读到 Cause 某位，按 nc4f08738 && n3fccf331 == 5'd13 并进去
    assign ndca41fe4           = ne521c700;
    assign ndf558811         = nf1d50be7;
    assign nfb6889fa        = nf949c00b;
    assign n4d5f9c09     = 5'b0;
    assign n8268124d = 1'h0;
    assign n346d0e50         = 32'h0;
    assign co_memory_exception         = n37c37a77;

    // ---- W ----
    assign n11981a78      = n897f0636;
    assign n697a1c41       = nfb98488f;
    assign n4062bbd5      = n528dace4;
    assign grf_we_w    = n77d57a7c;
    assign grf_addr_w  = n2b54e9bc;
    assign grf_wdata_w = n1a0071ae;

    // ---- 受理 ----
    // 受理异常 / 中断时 PC 跳到哪（入口可设、按异常码分开的题改这里；这一次的码是 n0bebab03）
    assign co_exception_vector = `n8f8122b3;

    // ---- CP0 老寄存器与受理 ----
    // 这些钩子都在 M 级算，只能用 M 级的信号和 n79752305 / n0839befa / nbc803478 / cxN（不要用 n986f28e5、n0927d660，会成环）。
    // 新中断源（计数比较中断、软件中断位……）：并进 n33832c30 那一位，IM 照常屏蔽、Cause.IP 跟着亮（寄存的，晚一拍）
    assign n33832c30   = co_interrupt_lines;
    // 中断受理条件另有规矩（不看 IE、只看某几位、内部标志不进 IP 也要触发）就改这里
    assign co_interrupt_request     = n2659bd03;
    // 异常受理条件：EXL = 1 时某个异常也受理（嵌套）、某个码不受理当 nop，改这里
    assign n6d84aa8c    = !n79752305[1] && co_memory_exception != `n43388dbf;
    // 受理时 SR 新值：受理时清 IE、把旧 IE / 旧模式存进 SR 某位（像 MIPS 的 KUo/IEo 栈），改这里
    assign nbd782a0d      = n79752305 | 32'b10;
    // 受理时 EPC 新值：EPC 记下一条、延迟槽不回退等改这里
    assign n29b3950c     = nf923c223 ? pc_m - 32'b100 : pc_m;
    // 受理时 Cause.BD 新值
    assign naab4e9e7      = nf923c223;
    // 受理时写进 Cause[6:2] 的码：中断要分号、异常码重映射改这里（co_exception_vector、计数题也读它）
    assign n0bebab03    = co_interrupt_request ? `nc75447ab : co_memory_exception;
    // mtc0 写 SR / Cause / EPC 哪些位能写：Cause 的 BD、ExcCode 可写（erets 类）→ nb3492c1c = 32'h8000007c；
    //   SR 新增可写位 → ndc96d1d6 加上那几位；EPC 低两位只读 → n57265414 = 32'hfffffffc
    assign ndc96d1d6    = 32'b1111110000000011;
    assign nb3492c1c = 32'b0;
    assign n57265414   = 32'b11111111111111111111111111111111;
    // nc8e83c2d 时 SR 新值在下面的 function n158fe25a 里改（M 级真执行时用，D/E 级的 n0927d660、n986f28e5 也用它算）：
    //   例：nc8e83c2d 恢复受理时存下的 IE → n158fe25a = (s & ~32'h3) | s[某位]
    // D 级算不算跳转（决定 F 级那条的 BD）：新跳转不登记 n362d2a9a、只改 co_next_pc 时，在这里补上 (nf306af00 == N)
    assign n03331e61      = n2fbb1fe2 != `n17cf8a11;
    // mfc0 当拍读到新中断源：Cause.IP 是寄存的，晚一拍；要当拍读到就在 ne4fe0bc8 里按 nc4f08738 && n3fccf331 == 13 把那一位并进去：
    //   ne4fe0bc8 = (nc4f08738 && n3fccf331 == 5'd13) ? (dm_rdata_m_raw | (标志 << 位号)) : dm_rdata_m_raw

    // ---- CP0 扩展寄存器 n7e8e28cc～nd841dcbd ----
    // 填了编号（18、19……，别用 12～14）就是一个 mfc0 / mtc0 都能读写的 32 位寄存器，复位为 cxN_rst。
    //   只读（mtc0 写不进）           → 把 cxN_we 改成硬件什么时候写，cxN_wdata 写什么
    //   mtc0 能写、硬件也会改         → cxN_we = cxN_mtc0_hit || 硬件条件；cxN_wdata = cxN_mtc0_hit ? rd2_m_fwd : 硬件值
    //   只有某几位能写                → cxN_wdata = (rd2_m_fwd & 掩码) | (cxN & ~掩码)
    //   软件看不见的内部状态（标志位） → 编号留 0，只改 cxN_we / cxN_wdata
    // 规矩：
    //   1. 硬件写的条件都要 && co_memory_stage_commit（被异常 / 中断取消的指令不能改状态）；都在 M 级写。
    //   2. M 级用 cxN、E 级用 cxN_e：前面指令的改动都已算进去（cxN_e = M 级那条这拍写完后的值），不用自己写转发。
    //      D 级用 cxN_d、n7f88c5cf：只差 E 级那条，E 级有会改它的指令就自己写暂停，nca93cb37 = (用到它的条件) && (n7bf0362e == 5'd18 || ...)。
    //   3. mfc0 读 cxN 照 lw 走（M 级读、Tnew 照旧），不用另外管转发。
    //   4. cxN_we / cxN_wdata 只用 M 级的信号（co_memory_stage_commit、mtc0 hit、nb36c9c43、cxN……），不要用 cxN_e。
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

    // ---- nc8e83c2d 时 SR 的新值 ----
    // 默认清 EXL。改它就同时改了 M 级 nc8e83c2d 真执行时的 SR、n986f28e5（M 级 nc8e83c2d）、n0927d660（E 级 nc8e83c2d）。
    function [31:0] n158fe25a;
        input [31:0] s;
        begin
            n158fe25a = s & ~32'b10;
        end
    endfunction

    // ---- 小工具 ----
    // n279300ec(n5f49879c)：n5f49879c 里 1 的个数。例：n279300ec({n7e8e28cc[31:16], n51a716cd[31:16]}) 是两个高 16 位合计几个 1。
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
