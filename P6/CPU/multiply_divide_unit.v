`include "instruction_encodings.v"
module co_multiply_divide_unit (
    input  wire        clk,
    input  wire        reset,
    input  wire [31:0] n0cd2beb7,      // ne2481234 的值
    input  wire [31:0] n1bf879db,      // nea89b91e 的值
    input  wire [ 3:0] n293b1d47,     // n51d18e37（4c 接线时会先用 valid_e 挡一下）
    output wire        n677c97f1,  // 这一拍刚启动乘除
    output wire        n8d611c00,   // 正在忙
    output wire [31:0] n46887bd2,
    output wire [31:0] na859f9c4
);
    reg [31:0] n157251cc;
    reg [31:0] n5a60fd19;
    reg [ 3:0] n8517f569;
    assign n46887bd2 = n157251cc;
    assign na859f9c4 = n5a60fd19;
    assign n8d611c00 = n8517f569 != 0 ? 1 : 0;
    assign n677c97f1 = (n293b1d47 == `nf269ff6d | n293b1d47 == `n7dee88a0 | n293b1d47 == `nbd8ad33f | n293b1d47 == `n09d03d47) ? 1 : 0;
    always @(posedge clk) begin
        if (reset) begin
            n157251cc <= 0;
            n5a60fd19 <= 0;
            n8517f569 <= 0;
        end else if (n8517f569 != 0) begin
            n8517f569 <= n8517f569 - 1;
        end else begin
            case (n293b1d47)
                `nbd8ad33f: begin
                    {n157251cc, n5a60fd19} <= $signed(n0cd2beb7) * $signed(n1bf879db);
                    n8517f569 <= 5;
                end
                `n09d03d47: begin
                    {n157251cc, n5a60fd19} <= n0cd2beb7 * n1bf879db;
                    n8517f569 <= 5;
                end
                `nf269ff6d: begin
                    if (n1bf879db != 0) begin
                        n157251cc <= $signed(n0cd2beb7) % $signed(n1bf879db);
                        n5a60fd19 <= $signed(n0cd2beb7) / $signed(n1bf879db);
                    end
                    n8517f569 <= 10;
                end
                `n7dee88a0: begin
                    if (n1bf879db != 0) begin
                        n157251cc <= n0cd2beb7 % n1bf879db;
                        n5a60fd19 <= n0cd2beb7 / n1bf879db;
                    end
                    n8517f569 <= 10;
                end
                `nf5cc2118: n157251cc <= n0cd2beb7;
                `n944ce8c3: n5a60fd19 <= n0cd2beb7;
                default:   ;
            endcase
        end
    end
endmodule
