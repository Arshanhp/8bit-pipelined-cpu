`timescale 1ns/1ps

module tb_alu;
    reg [7:0] a;
    reg [7:0] b;
    reg [3:0] op;
    reg cin;
    wire [7:0] out;
    wire flag_c;
    wire flag_z;
    wire flag_n;

    alu uut (
        .a(a),
        .b(b),
        .op(op),
        .cin(cin),
        .out(out),
        .flag_c(flag_c),
        .flag_z(flag_z),
        .flag_n(flag_n)
    );

    initial begin
        a = 8'h12; b = 8'h34; op = 4'b0000; cin = 1'b0;
        #10;
        a = 8'hFF; b = 8'h01; op = 4'b0000; cin = 1'b1;
        #10;
        a = 8'hF0; b = 8'h0F; op = 4'b0001; cin = 1'b0;
        #10;
        a = 8'h55; b = 8'hAA; op = 4'b0010; cin = 1'b0;
        #10;
        a = 8'h11; b = 8'h22; op = 4'b0011; cin = 1'b0;
        #10;
        $stop;
    end
endmodule

