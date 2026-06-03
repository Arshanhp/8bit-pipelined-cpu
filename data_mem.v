
module data_mem(
    input  wire        clk,
    input  wire        rst,
    input  wire        write_en,
    input  wire [12:0] addr,
    input  wire [7:0]  write_data,
    output wire [7:0]  read_data
);

    reg [7:0] mem [0:8191];
    integer i;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < 8192; i = i + 1)
                mem[i] <= 8'h00;
        end else if (write_en) begin
            mem[addr] <= write_data;
        end
    end

    assign read_data = mem[addr];

endmodule
