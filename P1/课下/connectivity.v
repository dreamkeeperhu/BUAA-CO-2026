module connectivity (
    input wire [2:0] a0,
    input wire [2:0] b0,
    input wire [2:0] a1,
    input wire [2:0] b1,
    input wire [2:0] a2,
    input wire [2:0] b2,
    input wire [2:0] query_u,
    input wire [2:0] query_v,
    output wire connected
);
    integer father[0:7];
    integer i;
    assign connected = (father[query_u] == father[query_v]);
    always @(*) begin
        for (i = 0; i < 8; i = i + 1) begin
            father[i] = i;
        end
        if (a0 == a1 || a0 == b1 || b0 == a1 || b0 == b1) begin
            father[a1] = father[b0];
            father[b1] = father[b0];
            if (a1 == a2 || a1 == b2 || b1 == a2 || b1 == b2) begin
                father[a2] = father[b0];
                father[b2] = father[b0];
            end
            if (a0 == a2 || a0 == b2 || b0 == a2 || b0 == b2) begin
                father[a2] = father[b0];
                father[b2] = father[b0];
            end
        end else if (a0 == a2 || a0 == b2 || b0 == a2 || b0 == b2) begin
            father[a2] = father[b0];
            father[b2] = father[b0];
            if (a1 == a2 || a1 == b2 || b1 == a2 || b1 == b2) begin
                father[a1] = father[b0];
                father[b1] = father[b0];
            end
        end else if (a1 == a2 || a1 == b2 || b1 == a2 || b1 == b2) begin
            father[a2] = father[b1];
            father[b2] = father[b1];
        end
        father[a0] = father[b0];
        father[a1] = father[b1];
        father[a2] = father[b2];
    end
endmodule
