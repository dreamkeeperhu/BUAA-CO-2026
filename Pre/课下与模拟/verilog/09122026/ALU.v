module ALU(
    input [3:0] inA,
    input [3:0] inB,
    input [1:0] inC,
    input [1:0] op,
    output reg [3:0] ans
);
always @(*) begin
    if (op == 2'b00)begin
        ans = $signed(inA) >>> inC;
    end else if(op == 2'b01)begin
        ans = inA >> inC;
    end else if(op == 2'b10)begin
        ans = inA - inB;
    end else begin
       ans = inA + inB; 
    end
end
endmodule