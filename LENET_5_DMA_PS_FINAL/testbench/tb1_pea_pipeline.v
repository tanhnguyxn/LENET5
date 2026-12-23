`timescale 1ns/1ps
// ============================================================================
// TB1 - CHUNG MINH PEA_5x5 LA MOT DUONG ONG 6 TANG, II = 1
//   PEA = PE (1 thanh ghi nhan) + Adder_Tree_25 (5 thanh ghi cong)
//
// KB1  Mot cua so duy nhat       -> do DO TRE            (mong doi 6 chu ky)
// KB2  10 cua so lien tiep       -> in BAN DO TANG       (6 cua so nam o 6 tang)
// KB3  Dong vao co khoang trong  -> khoang trong di theo, du lieu khong lan nhau
// KB4  500 cua so ngau nhien     -> dung ca 4 bank, co so am
// KB5  Cung 100 cua so: cho xong roi moi dua vao  vs  dua vao lien tuc
//
// Quy uoc: tin hieu vao doi ngay sau suon len; moi thu duoc doc o suon xuong
// (giua chu ky). Vao o chu ky t, ra o chu ky t+6 thi do tre = 6.
// ============================================================================
module tb1_pea_pipeline;
    localparam LAT = 6;                      // do tre mong doi

    reg clk = 0, rst_n = 0;
    always #5 clk = ~clk;
    integer cyc = 0;
    always @(posedge clk) cyc = cyc + 1;

    reg                w_load = 0, vin = 0;
    reg  [100*16-1:0]  weights = 0;
    reg  [25*16-1:0]   window = 0;
    wire [4*48-1:0]    psum;
    wire               vout;

    PEA_5x5 #(.DATA_WIDTH(16), .FRAC_BITS(8), .ACC_WIDTH(48)) dut (
        .clk_i(clk), .rst_n_i(rst_n), .weight_load_i(w_load), .weight_i(weights),
        .window_i(window), .valid_i(vin), .psum_o(psum), .valid_o(vout));

    // ------------------------------------------------------------------------
    // Bang diem: moi cua so vao -> tinh san 4 ket qua dung va ghi chu ky vao.
    // Moi ket qua ra -> so gia tri va so do tre.
    // ------------------------------------------------------------------------
    reg signed [47:0] exp_q [0:4095];        // 4 bank x 1024
    integer           t_q   [0:1023];
    integer wr = 0, rd = 0, err_val = 0, err_lat = 0;
    integer first_in = -1, last_out = -1, run = 0, max_run = 0;
    integer b, i;
    reg signed [47:0] acc;
    reg signed [31:0] prod;

    always @(negedge clk) if (rst_n) begin
        if (vin) begin
            for (b = 0; b < 4; b = b + 1) begin
                acc = 0;
                for (i = 0; i < 25; i = i + 1) begin
                    prod = $signed(window[i*16 +: 16]) * $signed(weights[(b*25+i)*16 +: 16]);
                    acc  = acc + (prod >>> 8);
                end
                exp_q[(wr % 1024)*4 + b] = acc;
            end
            t_q[wr % 1024] = cyc;
            if (first_in < 0) first_in = cyc;
            wr = wr + 1;
        end
        if (vout) begin
            for (b = 0; b < 4; b = b + 1)
                if ($signed(psum[b*48 +: 48]) !== exp_q[(rd % 1024)*4 + b]) err_val = err_val + 1;
            if (cyc - t_q[rd % 1024] != LAT) err_lat = err_lat + 1;
            rd = rd + 1; last_out = cyc;
            run = run + 1; if (run > max_run) max_run = run;
        end else run = 0;
    end

    // ------------------------------------------------------------------------
    // Ban do tang: KB2 dung weight = 1.0, moi diem anh cua cua so k = k.0
    // nen gia tri trong thanh ghi moi tang cho biet cua so nao dang o do:
    //   PE: k*65536 | tang cong 1..4: 2k, 4k, 8k, 16k (x256) | tang 5: 25k (x256)
    // ------------------------------------------------------------------------
    function [8*5:1] nm(input integer v);    // 0 -> "  .  ", 7 -> " W7  ", 10 -> " W10 "
        nm = v == 0 ? "  .  " : v < 10 ? {" W", 8'd48 + v[7:0], "  "} : {" W1", 8'd38 + v[7:0], " "};
    endfunction
    reg show = 0;
    integer t0 = 0, busy6 = 0, s0, s1, s2, s3, s4, s5, s6;
    always @(negedge clk) if (show) begin
        s0 = vin                                ? window[15:0] / 256                              : 0;
        s1 = dut.u_bank_0.product_valid_w[0]    ? dut.u_bank_0.product_w[31:0] / 65536            : 0;
        s2 = dut.u_bank_0.u_tree.valid_r[0]     ? dut.u_bank_0.u_tree.level0_r[0] / (2*256)       : 0;
        s3 = dut.u_bank_0.u_tree.valid_r[1]     ? dut.u_bank_0.u_tree.level1_r[0] / (4*256)       : 0;
        s4 = dut.u_bank_0.u_tree.valid_r[2]     ? dut.u_bank_0.u_tree.level2_r[0] / (8*256)       : 0;
        s5 = dut.u_bank_0.u_tree.valid_r[3]     ? dut.u_bank_0.u_tree.level3_r[0] / (16*256)      : 0;
        s6 = dut.u_bank_0.u_tree.valid_r[4]     ? dut.u_bank_0.u_tree.level4_r    / (25*256)      : 0;
        if (s1 && s2 && s3 && s4 && s5 && s6) busy6 = busy6 + 1;
        $display("MAP %6d | %s | %s | %s | %s | %s | %s | %s", cyc - t0, nm(s0), nm(s1), nm(s2), nm(s3), nm(s4), nm(s5), nm(s6));
    end

    // ------------------------------------------------------------------------
    integer seed = 20, k, n_fail = 0, cyc_seq, cyc_pipe, m;
    reg [15:0] pat_in, pat_out;

    task step;  begin @(posedge clk); #1; end endtask
    task flush; begin vin = 0; repeat (LAT + 2) step; end endtask
    task clear_board; begin wr = 0; rd = 0; err_val = 0; err_lat = 0; first_in = -1; run = 0; max_run = 0; end endtask
    task fill_window(input integer v);       // 25 diem anh cung gia tri v.0
        integer j; begin for (j = 0; j < 25; j = j + 1) window[j*16 +: 16] = v * 256; end endtask
    task random_window;
        integer j; begin for (j = 0; j < 25; j = j + 1) window[j*16 +: 16] = $random(seed); end endtask
    task check(input ok); begin
        if (ok) $display("  => PASS\n"); else begin $display("  => FAIL\n"); n_fail = n_fail + 1; end end endtask

    initial begin
        for (i = 0; i < 100; i = i + 1) weights[i*16 +: 16] = 16'h0100;   // 1.0
        repeat (3) step; rst_n = 1; step;
        w_load = 1; step; w_load = 0; step;

        $display("\n[KB1] Mot cua so duy nhat: do do tre");
        clear_board; fill_window(1); vin = 1; step; flush;
        $display("  vao chu ky %0d, ra chu ky %0d -> do tre = %0d (mong doi %0d)", first_in, last_out, last_out - first_in, LAT);
        check(rd == 1 && last_out - first_in == LAT && err_val == 0);

        $display("[KB2] 10 cua so W1..W10 lien tiep: cua so nao dang o tang nao (. = trong)");
        $display("MAP chu ky |  vao  |  PE   | cong1 | cong2 | cong3 | cong4 | cong5 -> ra");
        clear_board; t0 = cyc; show = 1;
        for (k = 1; k <= 10; k = k + 1) begin fill_window(k); vin = 1; step; end
        flush; show = 0;
        $display("  ket qua ra lien tuc: %0d/10, chu ky co du 6 cua so trong ong: %0d, sai: %0d", max_run, busy6, err_val);
        check(rd == 10 && max_run == 10 && busy6 == 5 && err_val == 0 && err_lat == 0);

        $display("[KB3] Dong vao co khoang trong: mau valid phai giu nguyen o dau ra");
        clear_board; pat_in = 16'b1101_0011_1010_0001; pat_out = 0;
        fork
            for (k = 15; k >= 0; k = k - 1) begin
                vin = pat_in[k]; random_window; step;
                if (k == 0) vin = 0;
            end
            begin repeat (LAT) step;
                for (m = 15; m >= 0; m = m - 1) begin pat_out[m] = vout; step; end end
        join
        flush;
        $display("  valid vao : %b\n  valid ra  : %b (sau %0d chu ky)\n  so ket qua: %0d, sai gia tri: %0d, sai do tre: %0d", pat_in, pat_out, LAT, rd, err_val, err_lat);
        check(pat_in == pat_out && rd == 8 && err_val == 0 && err_lat == 0);

        $display("[KB4] 500 cua so ngau nhien, 100 trong so ngau nhien co dau");
        clear_board;
        for (i = 0; i < 100; i = i + 1) weights[i*16 +: 16] = $random(seed);
        w_load = 1; step; w_load = 0; step;
        for (k = 0; k < 500; k = k + 1) begin random_window; vin = 1; step; end
        flush;
        $display("  vao: %0d cua so, ra: %0d x 4 bank, ra lien tuc: %0d, sai gia tri: %0d, sai do tre: %0d", wr, rd, max_run, err_val, err_lat);
        check(rd == 500 && max_run == 500 && err_val == 0 && err_lat == 0);

        $display("[KB5] Cung 100 cua so, cung phan cung, hai cach cap du lieu");
        clear_board;                                       // (a) cho ket qua roi moi dua cua so sau
        for (k = 0; k < 100; k = k + 1) begin
            random_window; vin = 1; step; vin = 0;
            while (!vout) step;
        end
        flush; cyc_seq = last_out - first_in + 1; m = err_val;
        clear_board;                                       // (b) moi chu ky mot cua so
        for (k = 0; k < 100; k = k + 1) begin random_window; vin = 1; step; end
        flush; cyc_pipe = last_out - first_in + 1;
        $display("  (a) khong goi dau: %0d chu ky\n  (b) pipeline     : %0d chu ky\n  tang toc = %0d.%02d lan", cyc_seq, cyc_pipe, cyc_seq/cyc_pipe, (cyc_seq*100/cyc_pipe)%100);
        check(cyc_seq == 100*LAT + 1 && cyc_pipe == 100 + LAT && err_val == 0 && m == 0);

        if (n_fail == 0) $display("TB1 KET QUA: PASS (5/5 kich ban)");
        else             $display("TB1 KET QUA: FAIL (%0d kich ban sai)", n_fail);
        $finish;
    end
endmodule
