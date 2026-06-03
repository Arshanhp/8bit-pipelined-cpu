
module reg_file(
    input  wire       clk,
    input  wire       rst,
    input  wire [1:0] read_sel1,
    input  wire [1:0] read_sel2,
    input  wire [1:0] write_sel,
    input  wire       write_en,
    input  wire [7:0] write_data,
    output wire [7:0] read_data1,
    output wire [7:0] read_data2
);

    reg [7:0] ac [0:3];
    integer i;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < 4; i = i + 1)
                ac[i] <= 8'h00;
        end else if (write_en) begin
            ac[write_sel] <= write_data;
        end
    end

    assign read_data1 = (write_en && (write_sel == read_sel1)) ? write_data : ac[read_sel1];
    assign read_data2 = (write_en && (write_sel == read_sel2)) ? write_data : ac[read_sel2];

endmodule
