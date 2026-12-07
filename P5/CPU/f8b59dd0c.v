module nca634f29 (
    input  wire        clk,
    input  wire        reset,
    input  wire        n776476bb,
    input  wire        n59d99b0b,
    input  wire [31:0] pc_d,
    input  wire [31:0] n8a4863be,
    input  wire        valid_d,
    input  wire [31:0] nbe869dc8,
    input  wire [31:0] n8078c206,
    input  wire        nb562a170,
    input  wire [31:0] n7282c0ec,
    input  wire [ 4:0] naa2f7ccd,
    input  wire [31:0] n822f97e5,
    output reg  [31:0] pc_e,
    output reg  [31:0] n04c44f49,
    output reg         valid_e,
    output reg  [31:0] nc6a8b675,
    output reg  [31:0] n6770e0d4,
    output reg         nf94416b5,
    output reg  [ 4:0] n955a2fdb,
    output reg  [31:0] n1427c405,
    output reg  [31:0] nd73c0b16
);
    always @(posedge clk) begin
        if (reset || n776476bb) begin
            pc_e    <= 0;
            n04c44f49 <= 0;
            valid_e <= 0;
            nc6a8b675   <= 0;
            n6770e0d4   <= 0;
            nf94416b5  <= 0;
            nd73c0b16   <= 0;
            n955a2fdb  <= 0;
            n1427c405 <= 0;
        end else if (n59d99b0b) begin
            pc_e    <= pc_d;
            n04c44f49 <= n8a4863be;
            valid_e <= valid_d;
            nc6a8b675   <= nbe869dc8;
            n6770e0d4   <= n8078c206;
            nf94416b5  <= nb562a170;
            nd73c0b16   <= n7282c0ec;
            n955a2fdb  <= naa2f7ccd;
            n1427c405 <= n822f97e5;
        end
    end
endmodule
