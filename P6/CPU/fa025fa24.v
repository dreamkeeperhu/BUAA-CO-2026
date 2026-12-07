module n1f201864 (
    input  wire        clk,
    input  wire        reset,
    input  wire        n7f2af3c2,
    input  wire [4:0]  n77ea469f,
    input  wire [4:0]  n1a402db8,
    input  wire [4:0]  nbf23fde7,
    input  wire [4:0]  n476cf8a1,
    input  wire [31:0] n20d71adc,
    output wire [31:0] n77f53680,
    output wire [31:0] n1adc5c79,
    output wire [31:0] n441ab9ba
);
    reg [31:0] n5be5bef3 [0:31];
    integer n98ac43b8;

    assign n77f53680 = (n77ea469f == 0) ? 0 : n5be5bef3[n77ea469f];
    assign n1adc5c79 = (n1a402db8 == 0) ? 0 : n5be5bef3[n1a402db8];
    assign n441ab9ba = (nbf23fde7 == 0) ? 0 : n5be5bef3[nbf23fde7];

    always @(posedge clk) begin
        if (reset) begin
            for (n98ac43b8 = 0; n98ac43b8 < 32; n98ac43b8 = n98ac43b8 + 1) begin
                n5be5bef3[n98ac43b8] <= 0;
            end
        end else if (n7f2af3c2) begin
            if (n476cf8a1 != 0) begin
                n5be5bef3[n476cf8a1] <= n20d71adc;
            end
        end
    end
endmodule
