`timescale 1ns / 1ps
`define n0c5801df 2'h0
`define naf9d6506 2'h1
`define n722d9948  2'h2
`define n20ff229b  2'h3

`define co_instruction_control   n3872fd5f[0]
`define n78b41b12 n3872fd5f[1]
`define nb79768e5  n3872fd5f[2]
// 课程提供的计时器。支持单次计数与周期中断。
module co_hardware_timer(
    input clk,
    input reset,
    input [31:2] n6b7a2599,
    input n68968a87,
    input [31:0] nfb3d8523,
    output [31:0] n8b03b078,
    output n6bedfe5e
    );

	reg [1:0] n33303710;
	reg [31:0] n3872fd5f [2:0];

	reg n02a121bc;
	assign n6bedfe5e = `co_instruction_control[3] & n02a121bc;

	assign n8b03b078 = n3872fd5f[n6b7a2599[3:2]];

	wire [31:0] na7cd0917 = n6b7a2599[3:2] == 0 ? {28'b0, nfb3d8523[3:0]} : nfb3d8523;

	integer n14867eb4;
	always @(posedge clk) begin
		if(reset) begin
			n33303710 <= 0;
			for(n14867eb4 = 0; n14867eb4 < 3; n14867eb4 = n14867eb4+1) n3872fd5f[n14867eb4] <= 0;
			n02a121bc <= 0;
		end
		else if(n68968a87) begin
			n3872fd5f[n6b7a2599[3:2]] <= na7cd0917;
		end
		else begin
			case(n33303710)
				`n0c5801df : if(`co_instruction_control[0]) begin
					n33303710 <= `naf9d6506;
					n02a121bc <= 1'h0;
				end
				`naf9d6506 : begin
					`nb79768e5 <= `n78b41b12;
					n33303710 <= `n722d9948;
				end
				`n722d9948  :
					if(`co_instruction_control[0]) begin
						if(`nb79768e5 > 1) `nb79768e5 <= `nb79768e5-1;
						else begin
							`nb79768e5 <= 0;
							n33303710 <= `n20ff229b;
							n02a121bc <= 1'h1;
						end
					end
					else n33303710 <= `n0c5801df;
				default : begin
					if(`co_instruction_control[2:1] == 2'h0) `co_instruction_control[0] <= 1'h0;
					else n02a121bc <= 1'h0;
					n33303710 <= `n0c5801df;
				end
			endcase
		end
	end

endmodule
