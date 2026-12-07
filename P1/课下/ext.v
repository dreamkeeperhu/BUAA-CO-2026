module ext (
    input  wire [15:0] imm,
    input  wire [ 1:0] EOp,
    output wire [31:0] ext
);
    assign ext = (EOp == 0) ? {{16{imm[15]}},imm}
               : (EOp == 1) ? {16'b0,imm}
               : (EOp == 2) ? {imm,16'b0}
               : (EOp == 3) ? {{14{imm[15]}},imm,2'b0}
               : 0;

endmodule
