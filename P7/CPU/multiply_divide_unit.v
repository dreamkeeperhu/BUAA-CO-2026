`include "instruction_encodings.v"
module co_multiply_divide_unit (
    input  wire        clk,
    input  wire        reset,
    input  wire [31:0] n8d136a39,      // nf753be3e 的值
    input  wire [31:0] nbab5f49f,      // nf9360140 的值
    input  wire [ 3:0] n9f5e0262,     // n47377a1c（4c 接线时会先用 valid_e 挡一下）
    output wire        n974274df,  // 这一拍刚启动乘除
    output wire        n0b2846bc,   // 正在忙
    output wire [31:0] n9d018261,
    output wire [31:0] n49445946
);
    reg [31:0] n64f6d33a;
    reg [31:0] n7891badf;
    reg [ 3:0] n53f700fb;
    assign n9d018261 = n64f6d33a;
    assign n49445946 = n7891badf;
    assign n0b2846bc = n53f700fb != 0 ? 1 : 0;
    assign n974274df = (n9f5e0262 == `nc6334955 | n9f5e0262 == `n2471ec41 | n9f5e0262 == `na308038d | n9f5e0262 == `nff69f762) ? 1 : 0;
    always @(posedge clk) begin
        if (reset) begin
            n64f6d33a <= 0;
            n7891badf <= 0;
            n53f700fb <= 0;
        end else if (n53f700fb != 0) begin
            n53f700fb <= n53f700fb - 1;
        end else begin
            case (n9f5e0262)
                `na308038d: begin
                    {n64f6d33a, n7891badf} <= $signed(n8d136a39) * $signed(nbab5f49f);
                    n53f700fb <= 5;
                end
                `nff69f762: begin
                    {n64f6d33a, n7891badf} <= n8d136a39 * nbab5f49f;
                    n53f700fb <= 5;
                end
                `nc6334955: begin
                    if (nbab5f49f != 0) begin
                        n64f6d33a <= $signed(n8d136a39) % $signed(nbab5f49f);
                        n7891badf <= $signed(n8d136a39) / $signed(nbab5f49f);
                    end
                    n53f700fb <= 10;
                end
                `n2471ec41: begin
                    if (nbab5f49f != 0) begin
                        n64f6d33a <= n8d136a39 % nbab5f49f;
                        n7891badf <= n8d136a39 / nbab5f49f;
                    end
                    n53f700fb <= 10;
                end
                `n93604f0a: n64f6d33a <= n8d136a39;
                `n35a5c6cb: n7891badf <= n8d136a39;
                default:   ;
            endcase
        end
    end
endmodule
