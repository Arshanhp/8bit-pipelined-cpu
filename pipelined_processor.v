
module pipelined_processor(
    input wire clk,
    input wire rst
);

    reg [12:0] pc;
    reg [12:0] tr;
    reg [4:0]  di;
    reg        flag_c;
    reg        flag_z;
    reg        flag_n;

    reg [7:0] if_id_ir1;
    reg [7:0] if_id_ir2;
    reg       if_id_is2byte;
    reg       if_id_valid;

    reg [7:0]  id_ex_ir1;
    reg [12:0] id_ex_addr;
    reg [7:0]  id_ex_val1;
    reg [7:0]  id_ex_val2;
    reg [1:0]  id_ex_rs1;
    reg [1:0]  id_ex_rs2;
    reg [1:0]  id_ex_rd;

    reg        id_ex_valid;
    reg        id_ex_regw;
    reg        id_ex_memr;
    reg        id_ex_memw;
    reg        id_ex_is_ldi;
    reg        id_ex_is_addr;
    reg        id_ex_update_flags;
    reg [3:0]  id_ex_alu_op;
    reg [4:0]  id_ex_ldi_val;

    reg        ex_mem_valid;
    reg        ex_mem_regw;
    reg        ex_mem_memw;
    reg        ex_mem_memr;
    reg        ex_mem_is_addr;
    reg        ex_mem_update_flags;
    reg [1:0]  ex_mem_rd;
    reg [7:0]  ex_mem_aluout;
    reg [7:0]  ex_mem_val1;
    reg [12:0] ex_mem_addr;
    reg [3:0]  ex_mem_alu_op;
    reg        ex_mem_c;
    reg        ex_mem_z;
    reg        ex_mem_n;

    reg        mem_wb_valid;
    reg        mem_wb_regw;
    reg [1:0]  mem_wb_rd;
    reg [7:0]  mem_wb_data;
    reg        mem_wb_update_flags;
    reg        mem_wb_c;
    reg        mem_wb_z;
    reg        mem_wb_n;

    reg fetch_state;

    wire [7:0] inst_byte;

    inst_mem IM (
        .addr(pc),
        .data(inst_byte)
    );

    wire [2:0] id_op3 = if_id_ir1[7:5];
    wire [3:0] id_op4 = if_id_ir1[7:4];

    wire id_is_addr_inst =
        if_id_valid &&
        if_id_is2byte &&
        (id_op3 <= 3'b011);

    wire id_is_jmp =
        if_id_valid &&
        if_id_is2byte &&
        (id_op3 == 3'b110);

    wire id_is_acc_inst =
        if_id_valid &&
        !if_id_is2byte &&
        (id_op4 >= 4'b1000) &&
        (id_op4 <= 4'b1011);

    wire id_is_ldi =
        if_id_valid &&
        !if_id_is2byte &&
        (id_op3 == 3'b111);

    wire id_is_valid_instruction =
        id_is_addr_inst ||
        id_is_jmp ||
        id_is_acc_inst ||
        id_is_ldi;

    wire [12:0] id_addr = {if_id_ir1[4:0], if_id_ir2};

    wire [1:0] dec_rs1 =
        id_is_addr_inst ? di[4:3] :
        id_is_acc_inst  ? if_id_ir1[3:2] :
                          2'b00;

    wire [1:0] dec_rs2 =
        id_is_acc_inst ? if_id_ir1[1:0] : 2'b00;

    wire [1:0] dec_rd =
        id_is_addr_inst ? di[4:3] :
        id_is_acc_inst  ? if_id_ir1[3:2] :
                          2'b00;

    wire id_uses_carry =
        (id_is_addr_inst && (id_op3 == 3'b010)) ||
        (id_is_acc_inst  && (id_op4 == 4'b1001));

    wire jump_taken =
        (di[2:1] == 2'b00) ? 1'b1  :
        (di[2:1] == 2'b01) ? flag_c :
        (di[2:1] == 2'b10) ? flag_z :
                             flag_n;

    wire [12:0] jump_target = id_addr;

    wire di_hazard_stall =
        id_ex_valid &&
        id_ex_is_ldi &&
        (id_is_addr_inst || id_is_jmp);

    wire jump_flag_stall =
        id_is_jmp &&
        (
            (id_ex_valid  && id_ex_update_flags)  ||
            (ex_mem_valid && ex_mem_update_flags) ||
            (mem_wb_valid && mem_wb_update_flags)
        );

    wire load_use_stall =
        if_id_valid &&
        (id_is_addr_inst || id_is_acc_inst) &&
        id_ex_valid &&
        id_ex_memr &&
        id_ex_regw &&
        (
            (id_ex_rd == dec_rs1) ||
            (id_is_acc_inst && (id_ex_rd == dec_rs2))
        );

    wire stall =
        di_hazard_stall ||
        jump_flag_stall ||
        load_use_stall;

    wire do_flush =
        id_is_jmp &&
        jump_taken &&
        !stall;

    wire [7:0] rf_r1;
    wire [7:0] rf_r2;

    reg_file RF (
        .clk(clk),
        .rst(rst),
        .read_sel1(dec_rs1),
        .read_sel2(dec_rs2),
        .write_sel(mem_wb_rd),
        .write_en(mem_wb_valid && mem_wb_regw),
        .write_data(mem_wb_data),
        .read_data1(rf_r1),
        .read_data2(rf_r2)
    );

    reg [3:0] dec_alu_op;

    always @(*) begin
        dec_alu_op = 4'b0011;

        if (id_is_addr_inst) begin
            case (id_op3)
                3'b010:  dec_alu_op = 4'b0000;
                3'b011:  dec_alu_op = 4'b0001;
                default: dec_alu_op = 4'b0011;
            endcase
        end else if (id_is_acc_inst) begin
            case (id_op4)
                4'b1000: dec_alu_op = 4'b0011;
                4'b1001: dec_alu_op = 4'b0000;
                4'b1010: dec_alu_op = 4'b0001;
                4'b1011: dec_alu_op = 4'b0010;
                default: dec_alu_op = 4'b0011;
            endcase
        end
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            pc            <= 13'h0000;
            fetch_state   <= 1'b0;
            if_id_ir1     <= 8'h00;
            if_id_ir2     <= 8'h00;
            if_id_is2byte <= 1'b0;
            if_id_valid   <= 1'b0;
        end else if (do_flush) begin
            pc            <= jump_target;
            fetch_state   <= 1'b0;
            if_id_ir1     <= 8'h00;
            if_id_ir2     <= 8'h00;
            if_id_is2byte <= 1'b0;
            if_id_valid   <= 1'b0;
        end else if (!stall) begin
            if (fetch_state == 1'b0) begin
                if_id_ir1   <= inst_byte;
                if_id_ir2   <= 8'h00;
                if_id_valid <= 1'b0;

                if ((inst_byte[7:5] <= 3'b011) || (inst_byte[7:5] == 3'b110)) begin
                    if_id_is2byte <= 1'b1;
                    fetch_state   <= 1'b1;
                end else begin
                    if_id_is2byte <= 1'b0;
                    fetch_state   <= 1'b0;
                    if_id_valid   <= 1'b1;
                end

                pc <= pc + 13'd1;
            end else begin
                if_id_ir2   <= inst_byte;
                if_id_valid <= 1'b1;
                fetch_state <= 1'b0;
                pc          <= pc + 13'd1;
            end
        end
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            tr                  <= 13'h0000;
            id_ex_valid         <= 1'b0;
            id_ex_ir1           <= 8'h00;
            id_ex_addr          <= 13'h0000;
            id_ex_val1          <= 8'h00;
            id_ex_val2          <= 8'h00;
            id_ex_rs1           <= 2'b00;
            id_ex_rs2           <= 2'b00;
            id_ex_rd            <= 2'b00;
            id_ex_regw          <= 1'b0;
            id_ex_memr          <= 1'b0;
            id_ex_memw          <= 1'b0;
            id_ex_is_ldi        <= 1'b0;
            id_ex_is_addr       <= 1'b0;
            id_ex_update_flags  <= 1'b0;
            id_ex_alu_op        <= 4'b0011;
            id_ex_ldi_val       <= 5'b00000;
        end else if (do_flush || stall || !if_id_valid || id_is_jmp || !id_is_valid_instruction) begin
            id_ex_valid         <= 1'b0;
            id_ex_ir1           <= 8'h00;
            id_ex_addr          <= 13'h0000;
            id_ex_val1          <= 8'h00;
            id_ex_val2          <= 8'h00;
            id_ex_rs1           <= 2'b00;
            id_ex_rs2           <= 2'b00;
            id_ex_rd            <= 2'b00;
            id_ex_regw          <= 1'b0;
            id_ex_memr          <= 1'b0;
            id_ex_memw          <= 1'b0;
            id_ex_is_ldi        <= 1'b0;
            id_ex_is_addr       <= 1'b0;
            id_ex_update_flags  <= 1'b0;
            id_ex_alu_op        <= 4'b0011;
            id_ex_ldi_val       <= 5'b00000;
        end else begin
            tr                  <= id_addr;
            id_ex_valid         <= 1'b1;
            id_ex_ir1           <= if_id_ir1;
            id_ex_addr          <= id_addr;
            id_ex_val1          <= rf_r1;
            id_ex_val2          <= rf_r2;
            id_ex_rs1           <= dec_rs1;
            id_ex_rs2           <= dec_rs2;
            id_ex_rd            <= dec_rd;
            id_ex_alu_op        <= dec_alu_op;
            id_ex_ldi_val       <= if_id_ir1[4:0];

            id_ex_regw          <= 1'b0;
            id_ex_memr          <= 1'b0;
            id_ex_memw          <= 1'b0;
            id_ex_is_ldi        <= 1'b0;
            id_ex_is_addr       <= 1'b0;
            id_ex_update_flags  <= 1'b0;

            if (id_is_addr_inst) begin
                id_ex_memr         <= (id_op3 != 3'b001);
                id_ex_memw         <= (id_op3 == 3'b001);
                id_ex_regw         <= (id_op3 != 3'b001);
                id_ex_is_addr      <= 1'b1;
                id_ex_update_flags <= (id_op3 != 3'b001);
            end else if (id_is_acc_inst) begin
                id_ex_regw         <= 1'b1;
                id_ex_is_addr      <= 1'b0;
                id_ex_update_flags <= (id_op4 != 4'b1000);
            end else if (id_is_ldi) begin
                id_ex_is_ldi       <= 1'b1;
                id_ex_update_flags <= 1'b1;
            end
        end
    end

    wire [7:0] mem_read_data;

    data_mem DM (
        .clk(clk),
        .rst(rst),
        .write_en(ex_mem_valid && ex_mem_memw),
        .addr(ex_mem_addr),
        .write_data(ex_mem_val1),
        .read_data(mem_read_data)
    );

    wire [7:0] alu_out_mem;
    wire       alu_c_mem;
    wire       alu_z_mem;
    wire       alu_n_mem;

    wire carry_for_ex =
        (ex_mem_valid && ex_mem_update_flags && ex_mem_is_addr) ? alu_c_mem :
        (ex_mem_valid && ex_mem_update_flags)                   ? ex_mem_c  :
        (mem_wb_valid && mem_wb_update_flags)                   ? mem_wb_c  :
                                                                  flag_c;

    wire carry_for_mem =
        (mem_wb_valid && mem_wb_update_flags) ? mem_wb_c : flag_c;

    alu ALU_MEM (
        .a(ex_mem_val1),
        .b(mem_read_data),
        .op(ex_mem_alu_op),
        .cin(carry_for_mem),
        .out(alu_out_mem),
        .flag_c(alu_c_mem),
        .flag_z(alu_z_mem),
        .flag_n(alu_n_mem)
    );

    wire fwd_a_from_ex_nonaddr =
        ex_mem_valid &&
        ex_mem_regw &&
        !ex_mem_is_addr &&
        (ex_mem_rd == id_ex_rs1);

    wire fwd_a_from_mem_addr =
        ex_mem_valid &&
        ex_mem_regw &&
        ex_mem_is_addr &&
        (ex_mem_rd == id_ex_rs1);

    wire fwd_a_from_wb =
        mem_wb_valid &&
        mem_wb_regw &&
        (mem_wb_rd == id_ex_rs1) &&
        !fwd_a_from_ex_nonaddr &&
        !fwd_a_from_mem_addr;

    wire fwd_b_from_ex_nonaddr =
        ex_mem_valid &&
        ex_mem_regw &&
        !ex_mem_is_addr &&
        (ex_mem_rd == id_ex_rs2);

    wire fwd_b_from_mem_addr =
        ex_mem_valid &&
        ex_mem_regw &&
        ex_mem_is_addr &&
        (ex_mem_rd == id_ex_rs2);

    wire fwd_b_from_wb =
        mem_wb_valid &&
        mem_wb_regw &&
        (mem_wb_rd == id_ex_rs2) &&
        !fwd_b_from_ex_nonaddr &&
        !fwd_b_from_mem_addr;

    wire [7:0] ex_a_fw =
        fwd_a_from_ex_nonaddr ? ex_mem_aluout :
        fwd_a_from_mem_addr   ? alu_out_mem    :
        fwd_a_from_wb         ? mem_wb_data    :
                                id_ex_val1;

    wire [7:0] ex_b_fw =
        fwd_b_from_ex_nonaddr ? ex_mem_aluout :
        fwd_b_from_mem_addr   ? alu_out_mem    :
        fwd_b_from_wb         ? mem_wb_data    :
                                id_ex_val2;

    wire [7:0] alu_b_ex =
        id_ex_is_ldi ? {3'b000, id_ex_ldi_val} : ex_b_fw;

    wire [7:0] alu_out_ex;
    wire       alu_c_ex;
    wire       alu_z_ex;
    wire       alu_n_ex;

    alu ALU_EX (
        .a(ex_a_fw),
        .b(alu_b_ex),
        .op(id_ex_alu_op),
        .cin(carry_for_ex),
        .out(alu_out_ex),
        .flag_c(alu_c_ex),
        .flag_z(alu_z_ex),
        .flag_n(alu_n_ex)
    );

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            di                  <= 5'b00000;
            ex_mem_valid        <= 1'b0;
            ex_mem_regw         <= 1'b0;
            ex_mem_memw         <= 1'b0;
            ex_mem_memr         <= 1'b0;
            ex_mem_is_addr      <= 1'b0;
            ex_mem_update_flags <= 1'b0;
            ex_mem_rd           <= 2'b00;
            ex_mem_aluout       <= 8'h00;
            ex_mem_val1         <= 8'h00;
            ex_mem_addr         <= 13'h0000;
            ex_mem_alu_op       <= 4'b0011;
            ex_mem_c            <= 1'b0;
            ex_mem_z            <= 1'b0;
            ex_mem_n            <= 1'b0;
        end else begin
            ex_mem_valid        <= id_ex_valid;
            ex_mem_regw         <= id_ex_valid && id_ex_regw;
            ex_mem_memw         <= id_ex_valid && id_ex_memw;
            ex_mem_memr         <= id_ex_valid && id_ex_memr;
            ex_mem_is_addr      <= id_ex_valid && id_ex_is_addr;
            ex_mem_update_flags <= id_ex_valid && id_ex_update_flags;
            ex_mem_rd           <= id_ex_rd;
            ex_mem_aluout       <= alu_out_ex;
            ex_mem_val1         <= ex_a_fw;
            ex_mem_addr         <= id_ex_addr;
            ex_mem_alu_op       <= id_ex_alu_op;
            ex_mem_c            <= alu_c_ex;
            ex_mem_z            <= alu_z_ex;
            ex_mem_n            <= alu_n_ex;

            if (id_ex_valid && id_ex_is_ldi)
                di <= id_ex_ldi_val;
        end
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            mem_wb_valid        <= 1'b0;
            mem_wb_regw         <= 1'b0;
            mem_wb_rd           <= 2'b00;
            mem_wb_data         <= 8'h00;
            mem_wb_update_flags <= 1'b0;
            mem_wb_c            <= 1'b0;
            mem_wb_z            <= 1'b0;
            mem_wb_n            <= 1'b0;
        end else begin
            mem_wb_valid        <= ex_mem_valid;
            mem_wb_regw         <= ex_mem_valid && ex_mem_regw;
            mem_wb_rd           <= ex_mem_rd;
            mem_wb_update_flags <= ex_mem_valid && ex_mem_update_flags;

            if (ex_mem_is_addr) begin
                mem_wb_data <= alu_out_mem;
                mem_wb_c    <= alu_c_mem;
                mem_wb_z    <= alu_z_mem;
                mem_wb_n    <= alu_n_mem;
            end else begin
                mem_wb_data <= ex_mem_aluout;
                mem_wb_c    <= ex_mem_c;
                mem_wb_z    <= ex_mem_z;
                mem_wb_n    <= ex_mem_n;
            end
        end
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            flag_c <= 1'b0;
            flag_z <= 1'b0;
            flag_n <= 1'b0;
        end else if (mem_wb_valid && mem_wb_update_flags) begin
            flag_c <= mem_wb_c;
            flag_z <= mem_wb_z;
            flag_n <= mem_wb_n;
        end
    end

endmodule
