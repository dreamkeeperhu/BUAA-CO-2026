// CP0：SR(12)、Cause(13)、EPC(14)，放在 M 级。
//   这里只存寄存器：下一拍的值（n58f835e1 / n47c5a6fb / n94f2d89e）全在 pipeline_core.v 里算好送进来，
//   受理条件、写掩码、受理和 nc8e83c2d 时改什么都是 pipeline_core.v 加指令区"CP0 老寄存器与受理 "一节的钩子。
//   优先级（在 pipeline_core.v 里排）：reset > 受理 co_exception_request > mtc0 写 > nc8e83c2d；Cause.IP 每拍跟 n33832c30。
// 新 CP0 寄存器：首选 pipeline_core.v 加指令区的扩展寄存器 n7e8e28cc～nd841dcbd（填编号就能 mfc0/mtc0，CPU 各级都能直接读）。
`include "instruction_encodings.v"
module co_exception_registers (
    input  wire        clk,
    input  wire        reset,
    input  wire [ 4:0] n84d712ed,         // mfc0 的 n1f61390d 字段
    input  wire [31:0] n58f835e1,       // 下一拍的 SR
    input  wire [31:0] n47c5a6fb,    // 下一拍的 Cause
    input  wire [31:0] n94f2d89e,      // 下一拍的 EPC
    output wire [31:0] n7fddba30,
    output wire [31:0] n50a9ad71,       // SR 当前值（EXL = n50a9ad71[1]，IE = n50a9ad71[0]）
    output wire [31:0] ncbbedf86,    // Cause 当前值
    output wire [31:0] nbc803478           // EPC 当前值
);
    reg [31:0] n45a112a4;
    reg [31:0] n9980ae6e;
    reg [31:0] n08e46919;

    always @(posedge clk) begin
        if (reset) begin
            n45a112a4      <= 0;
            n9980ae6e   <= 0;
            n08e46919 <= 0;
        end else begin
            n45a112a4      <= n58f835e1;
            n9980ae6e   <= n47c5a6fb;
            n08e46919 <= n94f2d89e;
        end
    end

    assign n7fddba30 = (n84d712ed == 5'b1100) ? n45a112a4
                 : (n84d712ed == 5'b1101) ? n9980ae6e
                 : (n84d712ed == 5'b1110) ? n08e46919
                 :                   32'h0;
    assign nbc803478       = n08e46919;
    assign n50a9ad71    = n45a112a4;
    assign ncbbedf86 = n9980ae6e;
endmodule
