
`timescale 1ns/1ps

module alu(
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire [3:0] op,
    input  wire       cin,
    output reg  [7:0] out,
    output reg        flag_c,
    output wire       flag_z,
    output wire       flag_n
);

    reg [8:0] sum;

    always @(*) begin
        sum    = 9'h000;
        out    = 8'h00;
        flag_c = 1'b0;

        case (op)
            4'b0000: begin
                sum    = {1'b0, a} + {1'b0, b} + {8'b0, cin};
                out    = sum[7:0];
                flag_c = sum[8];
            end

            4'b0001: begin
                out    = a & b;
                flag_c = 1'b0;
            end

            4'b0010: begin
                out    = a | b;
                flag_c = 1'b0;
            end

            4'b0011: begin
                out    = b;
                flag_c = 1'b0;
            end

            default: begin
                out    = 8'h00;
                flag_c = 1'b0;
            end
        endcase
    end

    assign flag_z = (out == 8'h00);
    assign flag_n = out[7];

endmodule
