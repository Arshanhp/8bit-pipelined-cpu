
`timescale 1ns/1ps

module tb_inst_mem;
    reg [12:0] addr;
    wire [7:0] data;

    inst_mem uut (
        .addr(addr),
        .data(data)
    );

    initial begin
        addr = 13'd0;
        #10;
        addr = 13'd1;
        #10;
        $stop;
    end
endmodule
