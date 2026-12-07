module merge (
    input [31:0] in,
    output reg [31:0] out,
    output reg [7:0] score
);
    reg [3:0] A[0:7];
    reg [3:0] B[0:7];
    reg [3:0] lenA;
    reg [3:0] lenB;
    reg [3:0] i;
    reg tmp;
    always @(*) begin
        lenA  = 0;
        lenB  = 0;
        score = 0;
        out   = 0;
        for (i = 0; i < 8; i = i + 1) begin
            if (in[4*i+:4] != 4'b0000) begin
                A[lenA] = in[4*i+:4];
                lenA = lenA + 1;
            end
        end
        for (i = 0; i < lenA; tmp = tmp + 1) begin
            if (i + 1 < lenA) begin
                if (A[i] == A[i+1] && A[i] != 15) begin
                    B[lenB] = A[i] + 1;
                    lenB = lenB + 1;
                    score = score + A[i] + 1;
                    i = i + 2;
                end else begin
                    B[lenB] = A[i];
                    lenB = lenB + 1;
                    i = i + 1;
                end
            end else begin
                B[lenB] = A[i];
                lenB = lenB + 1;
                i = i + 1;
            end
        end
        for (i = 0; i < lenB; i = i + 1) begin
            out[4*i+:4] = B[i];
        end
    end
endmodule
