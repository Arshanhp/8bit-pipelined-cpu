
module inst_mem(
    input  wire [12:0] addr,
    output wire [7:0]  data
);

    reg [7:0] mem [0:8191];
    integer i;

    initial begin
        for (i = 0; i < 8192; i = i + 1)
            mem[i] = 8'h00;
        $readmemh("program.hex", mem);
    end

    assign data = mem[addr];

endmodule
