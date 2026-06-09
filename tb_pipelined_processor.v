`timescale 1ns/1ps

module tb_pipelined_processor;

    reg clk;
    reg rst;

    pipelined_processor dut (
        .clk(clk),
        .rst(rst)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count;
    integer fail_count;
    integer total_tests;

    initial begin
        pass_count  = 0;
        fail_count  = 0;
        total_tests = 0;

        $display("=========================================================");
        $display("  COMPREHENSIVE PIPELINE TESTBENCH (20 Phases, 44 Checks)");
        $display("  Instructions: LDA STA ADA ANA MVR ADR ANR ORR JMP LDI");
        $display("  Hazards: load-use, DI, jump-flag, forwarding, carry");
        $display("=========================================================");
        $display("");

        rst = 1;
        repeat(5) @(posedge clk);
        @(posedge clk);
        #1;
        rst = 0;
        #1;

        dut.DM.mem[13'h0100] = 8'h11;
        dut.DM.mem[13'h0101] = 8'h22;
        dut.DM.mem[13'h0102] = 8'h33;
        dut.DM.mem[13'h0103] = 8'h44;
        dut.DM.mem[13'h0104] = 8'h55;
        dut.DM.mem[13'h0105] = 8'hFF;
        dut.DM.mem[13'h0106] = 8'h77;
        dut.DM.mem[13'h0107] = 8'h0F;
        dut.DM.mem[13'h0108] = 8'hAB;
        dut.DM.mem[13'h0109] = 8'hCD;
        dut.DM.mem[13'h010A] = 8'hFF;
        dut.DM.mem[13'h010B] = 8'h01;
        dut.DM.mem[13'h010C] = 8'h00;
        dut.DM.mem[13'h010D] = 8'h80;
        dut.DM.mem[13'h010E] = 8'h7F;
        dut.DM.mem[13'h010F] = 8'hDE;
        dut.DM.mem[13'h0110] = 8'hDE;
        dut.DM.mem[13'h0111] = 8'hAD;
        dut.DM.mem[13'h0112] = 8'h42;
        dut.DM.mem[13'h0113] = 8'hBE;
        dut.DM.mem[13'h0114] = 8'h77;
        dut.DM.mem[13'h0115] = 8'h99;
        dut.DM.mem[13'h0116] = 8'h3F;
        dut.DM.mem[13'h0117] = 8'hC3;
        dut.DM.mem[13'h0118] = 8'h5A;
        dut.DM.mem[13'h0119] = 8'hF0;
        dut.DM.mem[13'h011A] = 8'h3C;
        dut.DM.mem[13'h011B] = 8'h01;
        dut.DM.mem[13'h011C] = 8'h0F;
        dut.DM.mem[13'h011D] = 8'h80;
        dut.DM.mem[13'h011E] = 8'h01;
        dut.DM.mem[13'h011F] = 8'hFF;
        dut.DM.mem[13'h0120] = 8'hEE;
        dut.DM.mem[13'h0121] = 8'hAA;
        dut.DM.mem[13'h0122] = 8'h55;

        $display("[INFO] Data memory preloaded (0x100-0x122, 35 values).");
        $display("[INFO] Reset released. Running 268-byte program...");
        $display("");

        repeat(1500) @(posedge clk);
        #1;

        $display("");
        $display("=========================================================");
        $display("  VERIFICATION RESULTS");
        $display("=========================================================");

        $display("");
        $display("--- [1] Register File ---");

        total_tests = total_tests + 1;
        if (dut.RF.ac[0] === 8'hFF) begin
            $display("  [PASS] AC0 = 0x%02X (expected 0xFF)", dut.RF.ac[0]);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] AC0 = 0x%02X (expected 0xFF)", dut.RF.ac[0]);
            fail_count = fail_count + 1;
        end

        total_tests = total_tests + 1;
        if (dut.RF.ac[1] === 8'hAA) begin
            $display("  [PASS] AC1 = 0x%02X (expected 0xAA)", dut.RF.ac[1]);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] AC1 = 0x%02X (expected 0xAA)", dut.RF.ac[1]);
            fail_count = fail_count + 1;
        end

        total_tests = total_tests + 1;
        if (dut.RF.ac[2] === 8'h0F) begin
            $display("  [PASS] AC2 = 0x%02X (expected 0x0F)", dut.RF.ac[2]);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] AC2 = 0x%02X (expected 0x0F)", dut.RF.ac[2]);
            fail_count = fail_count + 1;
        end

        total_tests = total_tests + 1;
        if (dut.RF.ac[3] === 8'hEE) begin
            $display("  [PASS] AC3 = 0x%02X (expected 0xEE)", dut.RF.ac[3]);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] AC3 = 0x%02X (expected 0xEE)", dut.RF.ac[3]);
            fail_count = fail_count + 1;
        end

        $display("");
        $display("--- [2] Direction Register ---");

        total_tests = total_tests + 1;
        if (dut.di === 5'b00000) begin
            $display("  [PASS] DI = 5'b%05b (expected 00000)", dut.di);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] DI = 5'b%05b (expected 00000)", dut.di);
            fail_count = fail_count + 1;
        end

        $display("");
        $display("--- [3] Program Counter ---");

        total_tests = total_tests + 1;
        if (dut.pc >= 13'd266 && dut.pc <= 13'd268) begin
            $display("  [PASS] PC = %0d (halt loop 266-268)", dut.pc);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] PC = %0d (expected 266-268)", dut.pc);
            fail_count = fail_count + 1;
        end

        $display("");
        $display("--- [4] Status Flags ---");

        total_tests = total_tests + 1;
        if (dut.flag_c === 1'b0) begin
            $display("  [PASS] C = 0 (expected 0)");
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] C = %0b (expected 0)", dut.flag_c);
            fail_count = fail_count + 1;
        end

        total_tests = total_tests + 1;
        if (dut.flag_z === 1'b1) begin
            $display("  [PASS] Z = 1 (expected 1, from final LDI 0x00)");
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] Z = %0b (expected 1)", dut.flag_z);
            fail_count = fail_count + 1;
        end

        total_tests = total_tests + 1;
        if (dut.flag_n === 1'b0) begin
            $display("  [PASS] N = 0 (expected 0)");
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] N = %0b (expected 0)", dut.flag_n);
            fail_count = fail_count + 1;
        end

        $display("");
        $display("--- [5] Phase 1: LDA/STA all ACs ---");

        total_tests = total_tests + 1;
        if (dut.DM.mem[13'h300] === 8'h11) begin
            $display("  [PASS] mem[0x300] = 0x%02X (LDA/STA AC0)", dut.DM.mem[13'h300]);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] mem[0x300] = 0x%02X (expected 0x11)", dut.DM.mem[13'h300]);
            fail_count = fail_count + 1;
        end

        total_tests = total_tests + 1;
        if (dut.DM.mem[13'h301] === 8'h22) begin
            $display("  [PASS] mem[0x301] = 0x%02X (LDA/STA AC1)", dut.DM.mem[13'h301]);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] mem[0x301] = 0x%02X (expected 0x22)", dut.DM.mem[13'h301]);
            fail_count = fail_count + 1;
        end

        total_tests = total_tests + 1;
        if (dut.DM.mem[13'h302] === 8'h33) begin
            $display("  [PASS] mem[0x302] = 0x%02X (LDA/STA AC2)", dut.DM.mem[13'h302]);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] mem[0x302] = 0x%02X (expected 0x33)", dut.DM.mem[13'h302]);
            fail_count = fail_count + 1;
        end

        total_tests = total_tests + 1;
        if (dut.DM.mem[13'h303] === 8'h44) begin
            $display("  [PASS] mem[0x303] = 0x%02X (LDA/STA AC3)", dut.DM.mem[13'h303]);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] mem[0x303] = 0x%02X (expected 0x44)", dut.DM.mem[13'h303]);
            fail_count = fail_count + 1;
        end

        $display("");
        $display("--- [6] Phase 2: ADA + ANA ---");

        total_tests = total_tests + 1;
        if (dut.DM.mem[13'h304] === 8'h66) begin
            $display("  [PASS] mem[0x304] = 0x%02X (0x11+0x55, &0xFF)", dut.DM.mem[13'h304]);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] mem[0x304] = 0x%02X (expected 0x66)", dut.DM.mem[13'h304]);
            fail_count = fail_count + 1;
        end

        total_tests = total_tests + 1;
        if (dut.DM.mem[13'h305] === 8'h09) begin
            $display("  [PASS] mem[0x305] = 0x%02X (0x22+0x77, &0x0F)", dut.DM.mem[13'h305]);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] mem[0x305] = 0x%02X (expected 0x09)", dut.DM.mem[13'h305]);
            fail_count = fail_count + 1;
        end

        $display("");
        $display("--- [7] Phase 3: MVR/ADR/ANR/ORR ---");

        total_tests = total_tests + 1;
        if (dut.DM.mem[13'h306] === 8'h78) begin
            $display("  [PASS] mem[0x306] = 0x%02X (ADR: 0xAB+0xCD)", dut.DM.mem[13'h306]);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] mem[0x306] = 0x%02X (expected 0x78)", dut.DM.mem[13'h306]);
            fail_count = fail_count + 1;
        end

        total_tests = total_tests + 1;
        if (dut.DM.mem[13'h307] === 8'h89) begin
            $display("  [PASS] mem[0x307] = 0x%02X (ANR: 0xCD&0xAB)", dut.DM.mem[13'h307]);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] mem[0x307] = 0x%02X (expected 0x89)", dut.DM.mem[13'h307]);
            fail_count = fail_count + 1;
        end

        total_tests = total_tests + 1;
        if (dut.DM.mem[13'h308] === 8'hEF) begin
            $display("  [PASS] mem[0x308] = 0x%02X (ORR: 0xAB|0xCD)", dut.DM.mem[13'h308]);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] mem[0x308] = 0x%02X (expected 0xEF)", dut.DM.mem[13'h308]);
            fail_count = fail_count + 1;
        end

        total_tests = total_tests + 1;
        if (dut.DM.mem[13'h309] === 8'h45) begin
            $display("  [PASS] mem[0x309] = 0x%02X (ADR: 0xCD+0x78+C0)", dut.DM.mem[13'h309]);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] mem[0x309] = 0x%02X (expected 0x45)", dut.DM.mem[13'h309]);
            fail_count = fail_count + 1;
        end

        $display("");
        $display("--- [8] Phase 4: Carry chain ---");

        total_tests = total_tests + 1;
        if (dut.DM.mem[13'h30A] === 8'h02) begin
            $display("  [PASS] mem[0x30A] = 0x%02X (0xFF+1->C=1, 0+1+1)", dut.DM.mem[13'h30A]);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] mem[0x30A] = 0x%02X (expected 0x02)", dut.DM.mem[13'h30A]);
            fail_count = fail_count + 1;
        end

        $display("");
        $display("--- [9] Phase 5: Zero/Negative flags ---");

        total_tests = total_tests + 1;
        if (dut.DM.mem[13'h30B] === 8'h00) begin
            $display("  [PASS] mem[0x30B] = 0x%02X (LDA 0x00, Z=1)", dut.DM.mem[13'h30B]);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] mem[0x30B] = 0x%02X (expected 0x00)", dut.DM.mem[13'h30B]);
            fail_count = fail_count + 1;
        end

        total_tests = total_tests + 1;
        if (dut.DM.mem[13'h30C] === 8'h80) begin
            $display("  [PASS] mem[0x30C] = 0x%02X (LDA 0x80, N=1)", dut.DM.mem[13'h30C]);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] mem[0x30C] = 0x%02X (expected 0x80)", dut.DM.mem[13'h30C]);
            fail_count = fail_count + 1;
        end

        total_tests = total_tests + 1;
        if (dut.DM.mem[13'h30D] === 8'h00) begin
            $display("  [PASS] mem[0x30D] = 0x%02X (ANA: 0x80&0x7F=0)", dut.DM.mem[13'h30D]);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] mem[0x30D] = 0x%02X (expected 0x00)", dut.DM.mem[13'h30D]);
            fail_count = fail_count + 1;
        end

        $display("");
        $display("--- [10] Phase 6: JMP unconditional ---");

        total_tests = total_tests + 1;
        if (dut.DM.mem[13'h30E] === 8'hDE) begin
            $display("  [PASS] mem[0x30E] = 0x%02X (JMP skip 7 traps)", dut.DM.mem[13'h30E]);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] mem[0x30E] = 0x%02X (expected 0xDE)", dut.DM.mem[13'h30E]);
            fail_count = fail_count + 1;
        end

        $display("");
        $display("--- [11] Phase 7: JMP Z=1 taken ---");

        total_tests = total_tests + 1;
        if (dut.DM.mem[13'h30F] === 8'hAD) begin
            $display("  [PASS] mem[0x30F] = 0x%02X (Z-jump taken)", dut.DM.mem[13'h30F]);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] mem[0x30F] = 0x%02X (expected 0xAD)", dut.DM.mem[13'h30F]);
            fail_count = fail_count + 1;
        end

        $display("");
        $display("--- [12] Phase 8: JMP Z=0 not taken ---");

        total_tests = total_tests + 1;
        if (dut.DM.mem[13'h310] === 8'hBE) begin
            $display("  [PASS] mem[0x310] = 0x%02X (Z-jump not taken)", dut.DM.mem[13'h310]);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] mem[0x310] = 0x%02X (expected 0xBE)", dut.DM.mem[13'h310]);
            fail_count = fail_count + 1;
        end

        $display("");
        $display("--- [13] Phase 9: JMP C=1 taken ---");

        total_tests = total_tests + 1;
        if (dut.DM.mem[13'h311] === 8'h77) begin
            $display("  [PASS] mem[0x311] = 0x%02X (C-jump taken)", dut.DM.mem[13'h311]);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] mem[0x311] = 0x%02X (expected 0x77)", dut.DM.mem[13'h311]);
            fail_count = fail_count + 1;
        end

        $display("");
        $display("--- [14] Phase 10: JMP N=1 taken ---");

        total_tests = total_tests + 1;
        if (dut.DM.mem[13'h312] === 8'h99) begin
            $display("  [PASS] mem[0x312] = 0x%02X (N-jump taken)", dut.DM.mem[13'h312]);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] mem[0x312] = 0x%02X (expected 0x99)", dut.DM.mem[13'h312]);
            fail_count = fail_count + 1;
        end

        $display("");
        $display("--- [15] Phase 11: JMP N=0 not taken ---");

        total_tests = total_tests + 1;
        if (dut.DM.mem[13'h313] === 8'hC3) begin
            $display("  [PASS] mem[0x313] = 0x%02X (N-jump not taken)", dut.DM.mem[13'h313]);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] mem[0x313] = 0x%02X (expected 0xC3)", dut.DM.mem[13'h313]);
            fail_count = fail_count + 1;
        end

        $display("");
        $display("--- [16] Phase 12: Load-use hazard ---");

        total_tests = total_tests + 1;
        if (dut.DM.mem[13'h314] === 8'hB4) begin
            $display("  [PASS] mem[0x314] = 0x%02X (LDA+ADR: 0x5A+0x5A)", dut.DM.mem[13'h314]);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] mem[0x314] = 0x%02X (expected 0xB4)", dut.DM.mem[13'h314]);
            fail_count = fail_count + 1;
        end

        total_tests = total_tests + 1;
        if (dut.DM.mem[13'h315] === 8'hF4) begin
            $display("  [PASS] mem[0x315] = 0x%02X (LDA+ORR: 0xF0|0xB4)", dut.DM.mem[13'h315]);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] mem[0x315] = 0x%02X (expected 0xF4)", dut.DM.mem[13'h315]);
            fail_count = fail_count + 1;
        end

        $display("");
        $display("--- [17] Phase 13: Forwarding chain ---");

        total_tests = total_tests + 1;
        if (dut.DM.mem[13'h316] === 8'h10) begin
            $display("  [PASS] mem[0x316] = 0x%02X (1->2->4->8->0x10)", dut.DM.mem[13'h316]);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] mem[0x316] = 0x%02X (expected 0x10)", dut.DM.mem[13'h316]);
            fail_count = fail_count + 1;
        end

        $display("");
        $display("--- [18] Phase 14: MVR forwarding chain ---");

        total_tests = total_tests + 1;
        if (dut.DM.mem[13'h317] === 8'h0F) begin
            $display("  [PASS] mem[0x317] = 0x%02X (MVR chain + ORR)", dut.DM.mem[13'h317]);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] mem[0x317] = 0x%02X (expected 0x0F)", dut.DM.mem[13'h317]);
            fail_count = fail_count + 1;
        end

        $display("");
        $display("--- [19] Phase 15: ADA carry chain ---");

        total_tests = total_tests + 1;
        if (dut.DM.mem[13'h318] === 8'h02) begin
            $display("  [PASS] mem[0x318] = 0x%02X (0x80+0x80->C, 0+1+1)", dut.DM.mem[13'h318]);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] mem[0x318] = 0x%02X (expected 0x02)", dut.DM.mem[13'h318]);
            fail_count = fail_count + 1;
        end

        $display("");
        $display("--- [20] Phase 16: ADR carry from ADA ---");

        total_tests = total_tests + 1;
        if (dut.DM.mem[13'h319] === 8'hFF) begin
            $display("  [PASS] mem[0x319] = 0x%02X (0xFF+0xFF+C1=0xFF)", dut.DM.mem[13'h319]);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] mem[0x319] = 0x%02X (expected 0xFF)", dut.DM.mem[13'h319]);
            fail_count = fail_count + 1;
        end

        $display("");
        $display("--- [21] Phase 17: DI hazard ---");

        total_tests = total_tests + 1;
        if (dut.DM.mem[13'h31A] === 8'hEE) begin
            $display("  [PASS] mem[0x31A] = 0x%02X (LDI->LDA stall)", dut.DM.mem[13'h31A]);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] mem[0x31A] = 0x%02X (expected 0xEE)", dut.DM.mem[13'h31A]);
            fail_count = fail_count + 1;
        end

        $display("");
        $display("--- [22] Phase 18: ANR zero ---");

        total_tests = total_tests + 1;
        if (dut.DM.mem[13'h31B] === 8'h00) begin
            $display("  [PASS] mem[0x31B] = 0x%02X (0xAA&0x55=0x00)", dut.DM.mem[13'h31B]);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] mem[0x31B] = 0x%02X (expected 0x00)", dut.DM.mem[13'h31B]);
            fail_count = fail_count + 1;
        end

        $display("");
        $display("--- [23] Phase 19: ORR 0xFF ---");

        total_tests = total_tests + 1;
        if (dut.DM.mem[13'h31C] === 8'hFF) begin
            $display("  [PASS] mem[0x31C] = 0x%02X (0x55|0xAA=0xFF)", dut.DM.mem[13'h31C]);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] mem[0x31C] = 0x%02X (expected 0xFF)", dut.DM.mem[13'h31C]);
            fail_count = fail_count + 1;
        end

        $display("");
        $display("--- [24] Phase 20: Final register snapshot ---");

        total_tests = total_tests + 1;
        if (dut.DM.mem[13'h3F0] === 8'hFF) begin
            $display("  [PASS] mem[0x3F0] = 0x%02X (final AC0)", dut.DM.mem[13'h3F0]);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] mem[0x3F0] = 0x%02X (expected 0xFF)", dut.DM.mem[13'h3F0]);
            fail_count = fail_count + 1;
        end

        total_tests = total_tests + 1;
        if (dut.DM.mem[13'h3F1] === 8'hAA) begin
            $display("  [PASS] mem[0x3F1] = 0x%02X (final AC1)", dut.DM.mem[13'h3F1]);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] mem[0x3F1] = 0x%02X (expected 0xAA)", dut.DM.mem[13'h3F1]);
            fail_count = fail_count + 1;
        end

        total_tests = total_tests + 1;
        if (dut.DM.mem[13'h3F2] === 8'h0F) begin
            $display("  [PASS] mem[0x3F2] = 0x%02X (final AC2)", dut.DM.mem[13'h3F2]);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] mem[0x3F2] = 0x%02X (expected 0x0F)", dut.DM.mem[13'h3F2]);
            fail_count = fail_count + 1;
        end

        total_tests = total_tests + 1;
        if (dut.DM.mem[13'h3F3] === 8'hEE) begin
            $display("  [PASS] mem[0x3F3] = 0x%02X (final AC3)", dut.DM.mem[13'h3F3]);
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] mem[0x3F3] = 0x%02X (expected 0xEE)", dut.DM.mem[13'h3F3]);
            fail_count = fail_count + 1;
        end

        $display("");
        $display("--- [25] Source data integrity (0x100-0x122) ---");

        total_tests = total_tests + 1;
        if (dut.DM.mem[13'h100] === 8'h11 && dut.DM.mem[13'h101] === 8'h22 &&
            dut.DM.mem[13'h102] === 8'h33 && dut.DM.mem[13'h103] === 8'h44 &&
            dut.DM.mem[13'h104] === 8'h55 && dut.DM.mem[13'h105] === 8'hFF &&
            dut.DM.mem[13'h106] === 8'h77 && dut.DM.mem[13'h107] === 8'h0F &&
            dut.DM.mem[13'h108] === 8'hAB && dut.DM.mem[13'h109] === 8'hCD &&
            dut.DM.mem[13'h10A] === 8'hFF && dut.DM.mem[13'h10B] === 8'h01 &&
            dut.DM.mem[13'h10C] === 8'h00 && dut.DM.mem[13'h10D] === 8'h80 &&
            dut.DM.mem[13'h10E] === 8'h7F && dut.DM.mem[13'h10F] === 8'hDE &&
            dut.DM.mem[13'h110] === 8'hDE && dut.DM.mem[13'h111] === 8'hAD &&
            dut.DM.mem[13'h112] === 8'h42 && dut.DM.mem[13'h113] === 8'hBE &&
            dut.DM.mem[13'h114] === 8'h77 && dut.DM.mem[13'h115] === 8'h99 &&
            dut.DM.mem[13'h116] === 8'h3F && dut.DM.mem[13'h117] === 8'hC3 &&
            dut.DM.mem[13'h118] === 8'h5A && dut.DM.mem[13'h119] === 8'hF0 &&
            dut.DM.mem[13'h11A] === 8'h3C && dut.DM.mem[13'h11B] === 8'h01 &&
            dut.DM.mem[13'h11C] === 8'h0F && dut.DM.mem[13'h11D] === 8'h80 &&
            dut.DM.mem[13'h11E] === 8'h01 && dut.DM.mem[13'h11F] === 8'hFF &&
            dut.DM.mem[13'h120] === 8'hEE && dut.DM.mem[13'h121] === 8'hAA &&
            dut.DM.mem[13'h122] === 8'h55) begin
            $display("  [PASS] All 35 source values intact");
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] Source data corrupted!");
            fail_count = fail_count + 1;
        end

        $display("");
        $display("--- [26] Trap region integrity ---");

        total_tests = total_tests + 1;
        if (dut.DM.mem[13'h10F] === 8'hDE) begin
            $display("  [PASS] Trap value 0xDE at 0x10F unchanged");
            pass_count = pass_count + 1;
        end else begin
            $display("  [FAIL] Trap at 0x10F = 0x%02X (expected 0xDE)",
                     dut.DM.mem[13'h10F]);
            fail_count = fail_count + 1;
        end

        $display("");
        $display("=========================================================");
        $display("  FINAL TEST SUMMARY");
        $display("=========================================================");
        $display("  Total Checks : %0d", total_tests);
        $display("  PASSED       : %0d", pass_count);
        $display("  FAILED       : %0d", fail_count);
        $display("=========================================================");
        $display("");

        if (fail_count == 0) begin
            $display("  +++++++++++++++++++++++++++++++++++++++++++++++++++++");
            $display("  +++   SUCCESS - ALL %0d TESTS PASSED             +++", total_tests);
            $display("  +++++++++++++++++++++++++++++++++++++++++++++++++++++");
        end else begin
            $display("  -----------------------------------------------------");
            $display("  ---   FAIL - %0d TEST(S) FAILED OUT OF %0d        ---", fail_count, total_tests);
            $display("  -----------------------------------------------------");
        end

        $display("");
        $display("=========================================================");
        $finish;
    end

    initial begin
        #2000000;
        $display("[ERROR] SIMULATION TIMEOUT!");
        $display("  *** FAIL ***");
        $finish;
    end

    initial begin
        $dumpfile("pipeline_tb_large.vcd");
        $dumpvars(0, tb_pipelined_processor);
    end

endmodule
