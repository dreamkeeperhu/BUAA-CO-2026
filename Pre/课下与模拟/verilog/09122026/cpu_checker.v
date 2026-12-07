module cpu_checker (
    input clk,
    input reset,
    input [7:0] char,
    input [15:0] freq,
    output reg [1:0] format_type,
    output reg [3:0] error_code
);
    integer state, count;
    reg [31:0] time_value, pc_value, grf_value, addr_value;
    initial begin
        state = 0;
        count = 0;
        time_value = 0;
        pc_value = 0;
        grf_value = 0;
        addr_value = 0;
    end
    always @(state or time_value or pc_value or grf_value or addr_value or freq) begin
        format_type = 2'b00;
        error_code  = 4'b0000;
        if (state == 14) begin
            format_type = 2'b01;
            error_code[0] = (time_value & ((freq >> 1) - 1)) != 0;
            error_code[1]=(pc_value<32'h00003000)||(pc_value>32'h00004fff)||(pc_value[1:0]!=2'b00);
            error_code[2] = 0;
            error_code[3] = (grf_value > 31);
        end else if (state == 15) begin
            format_type = 2'b10;
            error_code[0] = (time_value & ((freq >> 1) - 1)) != 0;
            error_code[1]=(pc_value<32'h00003000)||(pc_value>32'h00004fff)||(pc_value[1:0]!=2'b00);
            error_code[2] = (addr_value > 32'h00002fff) || (addr_value[1:0] != 2'b00);
            error_code[3] = 0;
        end
    end
    always @(posedge clk) begin
        if (reset) begin
            state <= 0;
            count <= 0;
            time_value <= 0;
            pc_value <= 0;
            grf_value <= 0;
            addr_value <= 0;
        end else begin
            if (state == 0) begin
                if (char == "^") begin
                    state <= 1;
                    count <= 0;
                    time_value <= 0;
                    pc_value <= 0;
                    grf_value <= 0;
                    addr_value <= 0;
                end else begin
                    state <= 0;
                    count <= 0;
                end
            end else if (state == 1) begin
                if ("0" <= char && char <= "9") begin
                    if (count >= 4) begin
                        state <= 0;
                        count <= 0;
                    end else begin
                        time_value <= (time_value << 3) + (time_value << 1) + char - "0";
                        count <= count + 1;
                    end
                end else if (char == "@" && count >= 1) begin
                    state <= 2;
                    count <= 0;
                    pc_value <= 0;
                end else begin
                    state <= 0;
                    count <= 0;
                end
            end else if (state == 2) begin
                if (("0" <= char && char <= "9") || ("a" <= char && char <= "f")) begin
                    if (count >= 8) begin
                        state <= 0;
                        count <= 0;
                    end else begin
                        if (char <= "9") pc_value <= (pc_value << 4) + char - "0";
                        else pc_value <= (pc_value << 4) + char - "a" + 10;
                        count <= count + 1;
                    end
                end else if (char == ":" && count == 8) begin
                    state <= 3;
                    count <= 0;
                end else begin
                    state <= 0;
                    count <= 0;
                end
            end else if (state == 3) begin
                if (char == " ") begin
                    state <= 3;
                end else if (char == "$") begin
                    state <= 4;
                    count <= 0;
                    grf_value <= 0;
                end else if (char == 8'd42) begin
                    state <= 9;
                    count <= 0;
                    addr_value <= 0;
                end else begin
                    state <= 0;
                    count <= 0;
                end
            end else if (state == 4) begin
                if ("0" <= char && char <= "9") begin
                    if (count >= 4) begin
                        state <= 0;
                        count <= 0;
                    end else begin
                        grf_value <= (grf_value << 3) + (grf_value << 1) + char - "0";
                        count <= count + 1;
                    end
                end else if (char == " " && count >= 1) begin
                    state <= 5;
                    count <= 0;
                end else if (char == "<" && count >= 1) begin
                    state <= 6;
                    count <= 0;
                end else begin
                    state <= 0;
                    count <= 0;
                end
            end else if (state == 5) begin
                if (char == " ") begin
                    state <= 5;
                end else if (char == "<") begin
                    state <= 6;
                end else begin
                    state <= 0;
                    count <= 0;
                end
            end else if (state == 6) begin
                if (char == "=") begin
                    state <= 7;
                    count <= 0;
                end else begin
                    state <= 0;
                    count <= 0;
                end
            end else if (state == 7) begin
                if (char == " ") begin
                    state <= 7;
                end else if (("0" <= char && char <= "9") || ("a" <= char && char <= "f")) begin
                    state <= 8;
                    count <= 1;
                end else begin
                    state <= 0;
                    count <= 0;
                end
            end else if (state == 8) begin
                if (("0" <= char && char <= "9") || ("a" <= char && char <= "f")) begin
                    if (count >= 8) begin
                        state <= 0;
                        count <= 0;
                    end else begin
                        count <= count + 1;
                    end
                end else if (char == "#" && count == 8) begin
                    state <= 14;
                    count <= 0;
                end else begin
                    state <= 0;
                    count <= 0;
                end
            end else if (state == 9) begin
                if (("0" <= char && char <= "9") || ("a" <= char && char <= "f")) begin
                    if (count >= 8) begin
                        state <= 0;
                        count <= 0;
                    end else begin
                        if (char <= "9") addr_value <= (addr_value << 4) + char - "0";
                        else addr_value <= (addr_value << 4) + char - "a" + 10;
                        count <= count + 1;
                    end
                end else if (char == " " && count == 8) begin
                    state <= 10;
                    count <= 0;
                end else if (char == "<" && count == 8) begin
                    state <= 11;
                    count <= 0;
                end else begin
                    state <= 0;
                    count <= 0;
                end
            end else if (state == 10) begin
                if (char == " ") begin
                    state <= 10;
                end else if (char == "<") begin
                    state <= 11;
                end else begin
                    state <= 0;
                    count <= 0;
                end
            end else if (state == 11) begin
                if (char == "=") begin
                    state <= 12;
                    count <= 0;
                end else begin
                    state <= 0;
                    count <= 0;
                end
            end else if (state == 12) begin
                if (char == " ") begin
                    state <= 12;
                end else if (("0" <= char && char <= "9") || ("a" <= char && char <= "f")) begin
                    state <= 13;
                    count <= 1;
                end else begin
                    state <= 0;
                    count <= 0;
                end
            end else if (state == 13) begin
                if (("0" <= char && char <= "9") || ("a" <= char && char <= "f")) begin
                    if (count >= 8) begin
                        state <= 0;
                        count <= 0;
                    end else begin
                        count <= count + 1;
                    end
                end else if (char == "#" && count == 8) begin
                    state <= 15;
                    count <= 0;
                end else begin
                    state <= 0;
                    count <= 0;
                end
            end else if (state == 14 || state == 15) begin
                if (char == "^") begin
                    state <= 1;
                    count <= 0;
                    time_value <= 0;
                    pc_value <= 0;
                    grf_value <= 0;
                    addr_value <= 0;
                end else begin
                    state <= 0;
                    count <= 0;
                end
            end else begin
                state <= 0;
                count <= 0;
            end
        end
    end
endmodule
