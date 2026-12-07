module nb15f40bd (
    input  wire        clk,
    input  wire        reset,
    input  wire        nda53e9ed,
    input  wire        nfdf6c0de,
    input  wire        n56af16b8,
    input  wire [31:0] pc_d,
    input  wire [31:0] n25d0323f,
    input  wire        valid_d,
    input  wire [31:0] n475b6c67,
    input  wire [31:0] n2d81a697,
    input  wire        n314fb874,
    input  wire [31:0] nc501f0a8,
    input  wire [31:0] n7b74ab94,
    input  wire [ 4:0] n5ab449db,
    input  wire [31:0] nf06234ec,
    input  wire [ 4:0] n732aacb2,
    input  wire        nfd2914ce,
    output reg  [31:0] pc_e,
    output reg  [31:0] n6abf30d2,
    output reg         valid_e,
    output reg  [31:0] n3c627373,
    output reg  [31:0] nd8f32d0b,
    output reg         ndd9fd3a9,
    output reg  [ 4:0] n8ba0a2ed,
    output reg  [31:0] na4a7b7b5,
    output reg  [31:0] na06ee127,
    output reg  [31:0] n7f6fad6f,
    output reg  [ 4:0] n2e543fee,
    output reg         n9703c8b1
);
    always @(posedge clk) begin
        if (reset || nda53e9ed) begin
            pc_e       <= 0;
            n6abf30d2    <= 0;
            valid_e    <= 0;
            n3c627373      <= 0;
            nd8f32d0b      <= 0;
            ndd9fd3a9     <= 0;
            na06ee127      <= 0;
            n7f6fad6f     <= 0;
            n8ba0a2ed  <= 0;
            na4a7b7b5 <= 0;
            n2e543fee <= 0;
            n9703c8b1       <= 0;
        end else if (nfdf6c0de) begin
            pc_e       <= pc_d;
            n6abf30d2    <= 0;
            valid_e    <= 0;
            n3c627373      <= 0;
            nd8f32d0b      <= 0;
            ndd9fd3a9     <= 0;
            na06ee127      <= 0;
            n7f6fad6f     <= 0;
            n8ba0a2ed  <= 0;
            na4a7b7b5 <= 0;
            n2e543fee <= 0;
            n9703c8b1       <= nfd2914ce;
        end else if (n56af16b8) begin
            pc_e       <= pc_d;
            n6abf30d2    <= n25d0323f;
            valid_e    <= valid_d;
            n3c627373      <= n475b6c67;
            nd8f32d0b      <= n2d81a697;
            ndd9fd3a9     <= n314fb874;
            na06ee127      <= nc501f0a8;
            n7f6fad6f     <= n7b74ab94;
            n8ba0a2ed  <= n5ab449db;
            na4a7b7b5 <= nf06234ec;
            n2e543fee <= n732aacb2;
            n9703c8b1       <= nfd2914ce;
        end
    end
endmodule
