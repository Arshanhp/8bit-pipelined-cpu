
`timescale 1ns/1ps

module tb_data_mem;
    reg clk;
    reg rst;
    reg write_en;
    reg [12:0] addr;
    reg [7:0] write_data;
    wire [7:0] read_data;

    data_mem uut (
        .clk(clk),
        .rst(rst),
        .write_en(write_en),
        .addr(addr),
        .write_data(write_data),
        .read_data(read_data)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0; rst = 1; write_en = 0; addr = 13'd0; write_data = 8'h00;
        #15;
        rst = 0;
        addr = 13'd25;
        #10;
        write_en = 1; write_data = 8'h5A;
        #10;
        write_en = 0;
        #10;
        $stop;
    end
endmodule
