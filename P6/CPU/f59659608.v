`include "fe26ec788.v"
module n0a7ef293 (
    input  wire [31:0] n93249572,
    input  wire [ 3:0] n04fb6848,
    input  wire        n7f2af3c2,
    input  wire [31:0] n061248c0,
    input  wire [31:0] nc9970214,
    output wire [ 3:0] n807ebc60,
    output wire [31:0] nd43ff5fe,
    output wire [31:0] n52aa92b1
);
    wire [ 4:0] n2a281137   = {n93249572[1:0], 3'h0};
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
