// M 级访存加工：纯组合，不译码、不存状态；控制和数据全由顶层给。
//   按访问宽度只看该看的地址位：字节看 n84d712ed[1:0]，半字只看 n84d712ed[1]，整字一位都不看
//       （地址没对齐时，访问的就是 n84d712ed 所在的那个半字 / 字，读、写、ne6edb3e7 一致）。
//   写：n8d8211b7 是没挪位的原值（字节/半字在低位），出来的 nadeac87d 挪到那个字节 / 半字的位置，整字原样送出；
//       ne6edb3e7 由 n4221d5c8、nc6078ac6、上面那几位地址决定（n4221d5c8 = 0 时为 0000）。
//   读：n22439553 是外部读出的整字，n7fddba30 是按 nc6078ac6 挑出字节/半字并符号扩展后的值（整字原样）。
//   异常：na7cd0917 / n7fae989b 地址没对齐、不在任何一段、用半字/字节访问 Timer、n7fae989b 写 Timer 的 COUNT。
`include "instruction_encodings.v"
module co_memory_access_stage (
    input  wire [31:0] n84d712ed,
    input  wire [ 3:0] nc6078ac6,
    input  wire        n4221d5c8,
    input  wire [31:0] n8d8211b7,
    input  wire [31:0] n22439553,
    input  wire        na7cd0917,
    input  wire        n7fae989b,
    output wire [ 3:0] ne6edb3e7,
    output wire [31:0] nadeac87d,
    output wire [31:0] n7fddba30,
    output wire        n7b7c075b,
    output wire        n0c2f9eed
);
    wire [ 4:0] n46652182   = (nc6078ac6 == `n939b05a9) ? {n84d712ed[1:0], 3'h0}   // 字节：偏移 × 8
                        : (nc6078ac6 == `n1b3f7919) ? {n84d712ed[1], 4'h0}    // 半字：只看 n84d712ed[1]
                        :                       5'b0;                 // 整字：不挪
    wire [31:0] nb0b82a63 = n22439553 >> n46652182;
    wire [ 7:0] n75743dee   = nb0b82a63[7:0];
    wire [15:0] nb4bc5532  = nb0b82a63[15:0];

    assign ne6edb3e7    = (!n4221d5c8)               ? 4'h0
                     : (nc6078ac6 == `n939b05a9) ? (4'h1 << n84d712ed[1:0])
                     : (nc6078ac6 == `n1b3f7919) ? (4'h3 << {n84d712ed[1], 1'h0})
                     :                       4'hf;
    assign nadeac87d = n8d8211b7 << n46652182;
    assign n7fddba30     = (nc6078ac6 == `n939b05a9) ? {{24{n75743dee[7]}}, n75743dee}
                     : (nc6078ac6 == `n1b3f7919) ? {{16{nb4bc5532[15]}}, nb4bc5532}
                     :                       n22439553;

    // 地址落在哪一段（和 address_bridge.v 一致）
    wire n77aaf5f3    = n84d712ed <= 32'b10111111111111;
    wire nc4e4507e   = n84d712ed >= 32'b111111100000000 && n84d712ed <= 32'b111111100001011;
    wire ncba4e7f7   = n84d712ed >= 32'b111111100010000 && n84d712ed <= 32'b111111100011011;
    wire nd6da8d38   = n84d712ed >= 32'b111111100100000 && n84d712ed <= 32'b111111100100011;
    wire nfb2a3c8a = (n84d712ed >= 32'b111111100001000 && n84d712ed <= 32'b111111100001011) || (n84d712ed >= 32'b111111100011000 && n84d712ed <= 32'b111111100011011);
    wire n36fb5122  = (nc6078ac6 == `nbd4c3a8d) ? n84d712ed[1:0] != 0
                   : (nc6078ac6 == `n1b3f7919) ? n84d712ed[0] != 0
                   :                       1'h0;
    wire n9467c7e4 = !n77aaf5f3 && !nc4e4507e && !ncba4e7f7 && !nd6da8d38;
    wire n9c6e3c7d = (nc4e4507e || ncba4e7f7) && nc6078ac6 != `nbd4c3a8d;

    assign n7b7c075b = na7cd0917  && (n36fb5122 || n9467c7e4 || n9c6e3c7d);
    assign n0c2f9eed = n7fae989b && (n36fb5122 || n9467c7e4 || n9c6e3c7d || nfb2a3c8a);
endmodule
