`timescale 1ns/1ps

module tb_reg_file;
    reg clk;
    reg rst;
    reg [1:0] read_sel1;
    reg [1:0] read_sel2;
    reg [1:0] write_sel;
    reg write_en;
    reg [7:0] write_data;
    wire [7:0] read_data1;
    wire [7:0] read_data2;

    reg_file uut (
        .clk(clk),
        .rst(rst),
        .read_sel1(read_sel1),
        .read_sel2(read_sel2),
        .write_sel(write_sel),
        .write_en(write_en),
        .write_data(write_data),
        .read_data1(read_data1),
        .read_data2(read_data2)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0; rst = 1; write_en = 0;
        read_sel1 = 2'b00; read_sel2 = 2'b00; write_sel = 2'b00; write_data = 8'h00;
        #15;
        rst = 0;
        #10;
        write_en = 1; write_sel = 2'b01; write_data = 8'hAA; read_sel1 = 2'b01;
        #10;
        write_en = 0;
        #10;
        $stop;
    end
endmodule

