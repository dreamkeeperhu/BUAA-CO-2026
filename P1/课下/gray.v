module gray (
    input  wire Clk,
    input  wire Reset,
    input  wire En,
    output wire [2:0] Output,
    output reg   Overflow
);
    reg [2:0] count = 0;
    always @(posedge Clk) begin
        if(Reset) begin
            Overflow <= 0;
            count <= 0;
        end else if(En) begin
            if(count == 7) begin
                Overflow <= 1;
            end
            count <= count + 1;
        end
    end
    assign Output = count ^ (count >> 1);
endmodule