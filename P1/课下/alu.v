module alu (
    input  wire [31:0] A,
    input  wire [31:0] B,
    input  wire [ 2:0] ALUOp,
    output reg  [31:0] C
);
    always @(*) begin
        case (ALUOp)
             0: C=A + B;
             1: C=A - B;
             2: C=A & B;
             3: C=A | B;
             4: C=A >> B;
             5: C= ($signed(A)) >>> B ;
             default: ;
        endcase
    end
endmodule