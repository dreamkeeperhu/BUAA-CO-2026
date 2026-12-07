module ne4e43c68 (
    input  wire        clk,
    input  wire        reset,
    input  wire        n59d99b0b,
    input  wire [31:0] nce8363a0,
    output wire [31:0] na6bc8000,
    output wire [31:0] ncf5c5ee9
);
    n24851990 n1ac54977 (
        .clk  (clk),
        .reset(reset),
        .n59d99b0b   (n59d99b0b),
        .nce8363a0  (nce8363a0),
        .n24851990   (na6bc8000)
    );

    nea0f4091 na52fb407 (
        .n8de1ef6d (na6bc8000),
        .ne104a5f4(ncf5c5ee9)
    );
endmodule
