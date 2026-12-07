module n37d46951 (
    input  wire [31:0] n7b07a754,
    input  wire [31:0] nc2776267,
    input  wire [ 3:0] need66f18,
    input  wire [31:0] n3a65072b,
    input  wire [31:0] n85a94f9f,
    input  wire [31:0] n46844207,
    output wire        n5ac66f12,
    output wire        n04cbb38b,
    output wire [31:0] n3b75bd0b,
    output wire [ 3:0] n7e2cdaf7,
    output wire [ 3:0] n0627e779
);
    wire n77aaf5f3 = n7b07a754 <= 32'b10111111111111;
    wire nc4e4507e = (n7b07a754 >= 32'b111111100000000) && (n7b07a754 <= 32'b111111100001011);
    wire ncba4e7f7 = (n7b07a754 >= 32'b111111100010000) && (n7b07a754 <= 32'b111111100011011);
    wire nd6da8d38 = (n7b07a754 >= 32'b111111100100000) && (n7b07a754 <= 32'b111111100100011);
    assign n7e2cdaf7 = n77aaf5f3 ? need66f18 : 4'h0;
    assign n0627e779 = nd6da8d38 ? need66f18 : 4'h0;
    assign n5ac66f12 = nc4e4507e && (need66f18 == 4'hf);
    assign n04cbb38b = ncba4e7f7 && (need66f18 == 4'hf);
    assign n3b75bd0b = n77aaf5f3 ? n3a65072b : nc4e4507e ? n85a94f9f : ncba4e7f7 ? n46844207 : 0;
endmodule
