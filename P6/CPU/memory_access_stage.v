// M 级访存加工：纯组合，不译码、不存状态；控制和数据全由顶层给。
//   写：n061248c0 是没挪位的原值（字节/半字在低位），出来的 nd43ff5fe 挪到地址对应的位置，
//       n807ebc60 由 n7f2af3c2、n04fb6848、地址低 2 位决定（n7f2af3c2 = 0 时为 0000）。
//   读：nc9970214 是外部读出的整字，n52aa92b1 是按 n04fb6848 挑出字节/半字并符号扩展后的值。
`include "instruction_encodings.v"
module co_memory_access_stage (
    input  wire [31:0] n93249572,
    input  wire [ 3:0] n04fb6848,
    input  wire        n7f2af3c2,
    input  wire [31:0] n061248c0,
    input  wire [31:0] nc9970214,
    output wire [ 3:0] n807ebc60,
    output wire [31:0] nd43ff5fe,
    output wire [31:0] n52aa92b1
);
    wire [ 4:0] n2a281137   = {n93249572[1:0], 3'h0};   // 字节偏移 × 8
    wire [31:0] nf3802260 = nc9970214 >> n2a281137;
    wire [ 7:0] n3eda89e0   = nf3802260[7:0];
    wire [15:0] n40d25cfe  = nf3802260[15:0];

    assign n807ebc60    = (!n7f2af3c2)               ? 4'h0
                     : (n04fb6848 == `n1cbcd4ed) ? (4'h1 << n93249572[1:0])
                     : (n04fb6848 == `n49e7fc25) ? (4'h3 << n93249572[1:0])
                     :                       4'hf;
    assign nd43ff5fe = n061248c0 << n2a281137;
    assign n52aa92b1     = (n04fb6848 == `n1cbcd4ed) ? {{24{n3eda89e0[7]}}, n3eda89e0}
                     : (n04fb6848 == `n49e7fc25) ? {{16{n40d25cfe[15]}}, n40d25cfe}
                     :                       nc9970214;
endmodule
