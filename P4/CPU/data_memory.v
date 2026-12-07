// DM：组合读、上升沿写；字节地址从 0 开始，按字访问。
`include "instruction_encodings.v"
module co_data_memory (
    input  wire        clk,
    input  wire        reset,
    input  wire        n9a330529,
    input  wire [31:0] nd85b7c2f,
    input  wire [31:0] nc49a71b8,
    output wire [31:0] nfb237e8f
);
    reg [31:0] n9b9535dd [0:`n35e1048c-1];
    integer n963c02dc;

    assign nfb237e8f = n9b9535dd[nd85b7c2f >> 2];

    always @(posedge clk) begin
        if (reset) begin
            for (n963c02dc = 0; n963c02dc < `n35e1048c; n963c02dc = n963c02dc + 1) begin
                n9b9535dd[n963c02dc] <= 0;
            end
        end else if (n9a330529) begin
            n9b9535dd[nd85b7c2f >> 2] <= nc49a71b8;
        end
    end
endmodule
