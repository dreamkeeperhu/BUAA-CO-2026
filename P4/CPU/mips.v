// P4 单周期 MIPS。每条指令在一拍内经过取指、译码、执行、访存和写回。
// 控制单元给出默认结果，文件末尾的扩展接口决定最终提交到 PC、GRF 和 DM 的值。
// 跳转直接改变下一条指令地址。jal 写 PC + 4，此阶段没有延迟槽。
`default_nettype none
`include "instruction_encodings.v"
module mips (
    input wire clk,
    input wire reset
);
    // ============================================================
    // 数据通路信号。寄存器编号为 5 位，寄存器读值为 32 位。
    // ============================================================
    // ---------------- PC / 指令 ----------------
    wire [31:0] co_current_pc;
    wire [31:0] co_instruction_word;
    wire [ 4:0] nf5ff5979;
    wire [ 4:0] na9851399;
    wire [ 4:0] nfb237e8f;
    wire [15:0] n45d73f5f;
    wire [31:0] n5757d288;
    wire [31:0] n7a738a28;       // co_current_pc + 4 + sext(imm) << 2
    wire [31:0] n5635ed96;       // {n5757d288[31:28], instr_index, 00}
    wire [31:0] co_default_next_pc;        // 按 n68c43edf 算的下一条 PC
    wire [31:0] co_next_pc;            // 【钩】最终下一条 PC

    // ---------------- co_instruction_control ----------------
    wire [ 3:0] na3a95207;
    wire [ 3:0] nd7cd64b4;
    wire [ 3:0] nfdce456e;
    wire        n540d1e68;      // co_instruction_control 的 n89d8032a
    wire [ 3:0] n68c43edf;
    wire [ 3:0] nd72bfd55;
    wire [ 3:0] nf2ab0ac6;          // 特殊指令编号，普通指令为 0

    // ---------------- 寄存器堆 / 比较 ----------------
    wire [31:0] n93de4582;            // nf5ff5979 的值
    wire [31:0] nf9811c87;            // na9851399 的值
    wire        neda97e74;       // branch_compare.v 比出来的跳不跳
    wire        n7275ee82;         // 【钩】ncfab6adb 类最终跳不跳

    // ---------------- ALU ----------------
    wire [31:0] n963bb004;
    wire [31:0] n104e465d;
    wire [31:0] n8fa2714a;
    wire [31:0] n9d182dbf;        // 【钩】最终 ALU 结果（访存类就是地址）

    // ---------------- DM ----------------
    wire [31:0] n836d60f5;        // 【钩】访存地址，默认 n9d182dbf
    wire        n89d8032a;          // 【钩】最终写使能
    wire [31:0] nffdd2e6e;       // 【钩】要存的数，默认 nf9811c87
    wire [31:0] ndc22c50d;   // DM 读出的数
    wire [31:0] n2f5aa544;       // 【钩】最终读数

    // ---------------- 写回 ----------------
    wire        n37c0d586;
    wire [ 4:0] n0c058617;
    wire [31:0] n1555f25a;
    wire        nbdad3560;         // 【钩】
    wire [ 4:0] n5b206819;       // 【钩】
    wire [31:0] nc003c219;      // 【钩】

    // ============================================================
    // co_instruction_control：单周期只要一份（写回相关的列在 writeback_stage.v 里译）
    // ============================================================
    co_instruction_control nc8fd1a0c (
        .co_instruction_word (co_instruction_word),
        .na3a95207 (na3a95207),
        .nd7cd64b4 (nd7cd64b4),
        .nfdce456e (nfdce456e),
        .n89d8032a (n540d1e68),
        .n68c43edf (n68c43edf),
        .nd72bfd55 (nd72bfd55),
        .nf2ab0ac6 (nf2ab0ac6)
    );

    // ============================================================
    // PC 与 IM
    // ============================================================
    co_current_pc nb0e0005e (
        .clk (clk),
        .reset (reset),
        .co_next_pc (co_next_pc),
        .co_current_pc (co_current_pc)
    );

    co_instruction_memory n5577989f (
        .nd85b7c2f (co_current_pc),
        .co_instruction_word (co_instruction_word)
    );

    assign nf5ff5979       = co_instruction_word[25:21];
    assign na9851399       = co_instruction_word[20:16];
    assign nfb237e8f       = co_instruction_word[15:11];
    assign n45d73f5f    = co_instruction_word[15:0];
    assign n5757d288      = co_current_pc + 4;
    assign n7a738a28 = n5757d288 + {{14{n45d73f5f[15]}}, n45d73f5f, 2'h0};
    assign n5635ed96 = {n5757d288[31:28], co_instruction_word[25:0], 2'h0};

    assign co_default_next_pc = (n68c43edf == `ncfab6adb && n7275ee82) ? n7a738a28
                   : (n68c43edf == `n9a0be7d9)               ? n93de4582
                   : (n68c43edf == `n50172034)              ? n5635ed96
                   :                                     n5757d288;

    // ============================================================
    // 寄存器堆与比较
    // ============================================================
    co_register_file ndf6abd37 (
        .clk (clk),
        .reset (reset),
        .n9cc7da88 (nf5ff5979),
        .n4a35d133 (na9851399),
        .n93de4582 (n93de4582),
        .nf9811c87 (nf9811c87),
        .n010ef750 (n5b206819),
        .nc49a71b8 (nc003c219),
        .n9a330529 (nbdad3560)
    );

    co_branch_compare n56e1f220 (
        .n6b717253 (n93de4582),
        .n506bc96e (nf9811c87),
        .n9b171e93 (nd72bfd55),
        .nde9790f8 (neda97e74)
    );

    // ============================================================
    // 扩展与 ALU
    // ============================================================
    assign n963bb004 = (nfdce456e == `n970cbd70) ? {{16{n45d73f5f[15]}}, n45d73f5f} : {16'h0, n45d73f5f};
    assign n104e465d = (na3a95207 == `n1dc3ca36) ? n963bb004 : nf9811c87;

    co_integer_alu nc71c17e7 (
        .n6b717253 (n93de4582),
        .n506bc96e (n104e465d),
        .n9b171e93 (nd7cd64b4),
        .ndb38b631 (n8fa2714a)
    );

    // ============================================================
    // DM
    // ============================================================
    co_data_memory n7c5b24ab (
        .clk (clk),
        .reset (reset),
        .n9a330529 (n89d8032a),
        .nd85b7c2f (n836d60f5),
        .nc49a71b8 (nffdd2e6e),
        .nfb237e8f (ndc22c50d)
    );

    // ============================================================
    // 写回
    // ============================================================
    co_writeback_stage n804c6a3a (
        .co_instruction_word (co_instruction_word),
        .co_current_pc (co_current_pc),
        .n93de4582 (n93de4582),
        .nf9811c87 (nf9811c87),
        .n9d182dbf (n9d182dbf),
        .n2f5aa544 (n2f5aa544),
        .nbdad3560 (n37c0d586),
        .n5b206819 (n0c058617),
        .nc003c219 (n1555f25a)
    );

    // ============================================================
    // 考场加指令区
    // ============================================================
    // 每个钩子一行，默认值 = 普通指令的行为。新指令在 instruction_control.v 编了 nf2ab0ac6 后，
    // 只改需要的那几行：  钩子 = (nf2ab0ac6 == N) ? 新行为 : 默认;
    //
    // 能用的数：n93de4582 nf9811c87 n9d182dbf n2f5aa544 nf5ff5979 na9851399 nfb237e8f n45d73f5f n963bb004 co_current_pc n5757d288 n7a738a28 n5635ed96 neda97e74
    // 单周期条件当场算、当场用，不需要 cond / tmp；要中间值就在这里自己声明一根 wire。
    // 题型速查见"加指令接口.md"。
    assign n7275ee82    = neda97e74;
    assign co_next_pc       = co_default_next_pc;
    assign n9d182dbf   = n8fa2714a;
    assign n836d60f5   = n9d182dbf;
    assign n89d8032a     = n540d1e68;
    assign nffdd2e6e  = nf9811c87;
    assign n2f5aa544  = ndc22c50d;
    assign nbdad3560    = n37c0d586;
    assign n5b206819  = n0c058617;
    assign nc003c219 = n1555f25a;

    // ============================================================
    // 输出日志（P4 规格原文格式，不带 $time；P5 起才带）
    // ============================================================
    always @(posedge clk) begin
        if (!reset && nbdad3560 && n5b206819 != 0) begin
            $display("@%h: $%d <= %h", co_current_pc, n5b206819, nc003c219);
        end
        if (!reset && n89d8032a) begin
            $display("@%h: *%h <= %h", co_current_pc, n836d60f5, nffdd2e6e);
        end
    end
endmodule
`default_nettype wire
