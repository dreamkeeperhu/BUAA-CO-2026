module BlockChecker (
    input wire clk,
    input wire reset,
    input wire [7:0] in,
    output wire result
);
    reg [5:0] A;
    reg [5:0] B;
    wire is_begin = A == 5;
    wire is_end = B == 3;
    reg [31:0] count;
    reg flag = 0;
    assign result = !flag && (is_begin ? 0 : is_end ? count == 1 : count == 0);
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            A <= 0;
            B <= 0;
            flag <= 0;
            count <= 0;
        end else if (in == " ") begin
            if (A == 5) begin
                count <= count + 1;
            end
            if (B == 3) begin
                count <= count - 1;
                if (count == 0) begin
                    flag <= 1;
                end
            end
            A <= 0;
            B <= 0;
        end else begin
            if (A == 0) begin
                if (in == "B" || in == "b") begin
                    A <= 1;
                end else begin
                    A <= 6;
                end
            end else if (A == 1) begin
                if (in == "E" || in == "e") begin
                    A <= 2;
                end else begin
                    A <= 6;
                end
            end else if (A == 2) begin
                if (in == "G" || in == "g") begin
                    A <= 3;
                end else begin
                    A <= 6;
                end
            end else if (A == 3) begin
                if (in == "I" || in == "i") begin
                    A <= 4;
                end else begin
                    A <= 6;
                end
            end else if (A == 4) begin
                if (in == "N" || in == "n") begin
                    A <= 5;
                end else begin
                    A <= 6;
                end
            end else begin
                A <= 6;
            end
            if (B == 0) begin
                if (in == "E" || in == "e") begin
                    B <= 1;
                end else begin
                    B <= 4;
                end
            end else if (B == 1) begin
                if (in == "N" || in == "n") begin
                    B <= 2;
                end else begin
                    B <= 4;
                end
            end else if (B == 2) begin
                if (in == "D" || in == "d") begin
                    B <= 3;
                end else begin
                    B <= 4;
                end
            end else begin
                B <= 4;
            end
        end
    end
endmodule
