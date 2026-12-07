module co_address_bridge (
    input  wire [31:0] co_bus_address,
    input  wire [31:0] co_bus_write_data,
    input  wire [ 3:0] co_bus_write_mask,
    input  wire [31:0] n3a65072b,
    input  wire [31:0] n85a94f9f,
    input  wire [31:0] n46844207,
    output wire        n5ac66f12,
    output wire        n04cbb38b,
    output wire [31:0] co_bus_read_data,
    output wire [ 3:0] n7e2cdaf7,
    output wire [ 3:0] n0627e779
);
    wire n77aaf5f3 = co_bus_address <= 32'b10111111111111;
    wire nc4e4507e = (co_bus_address >= 32'b111111100000000) && (co_bus_address <= 32'b111111100001011);
    wire ncba4e7f7 = (co_bus_address >= 32'b111111100010000) && (co_bus_address <= 32'b111111100011011);
    wire nd6da8d38 = (co_bus_address >= 32'b111111100100000) && (co_bus_address <= 32'b111111100100011);
    assign n7e2cdaf7 = n77aaf5f3 ? co_bus_write_mask : 4'h0;
    assign n0627e779 = nd6da8d38 ? co_bus_write_mask : 4'h0;
    assign n5ac66f12 = nc4e4507e && (co_bus_write_mask == 4'hf);
    assign n04cbb38b = ncba4e7f7 && (co_bus_write_mask == 4'hf);
    assign co_bus_read_data = n77aaf5f3 ? n3a65072b : nc4e4507e ? n85a94f9f : ncba4e7f7 ? n46844207 : 0;
endmodule
