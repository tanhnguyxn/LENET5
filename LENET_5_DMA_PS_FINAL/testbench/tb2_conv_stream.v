`timescale 1ns/1ps
// ============================================================================
// TB2 - CHUNG MINH LUONG CONV THAT LA DUONG ONG 10 TANG, II = 1
//   DUT: Conv_Controller (co Line_Buffer, Partial_Sum_Memory) + PEA_5x5
//   Bo nho trong so / bias / anh la mo hinh don gian, doc tre 1 chu ky
//   (giong Banked_RAM_128_16). Du lieu ngau nhien, co so am.
//   Cau hinh: anh 28x28, 2 kenh vao, 4 kenh ra -> 1 nhom, 2 luot quet.
//
// KB1  Dia chi doc phat lien tuc: 784 chu ky, khong co chu ky trong
// KB2  Theo dau diem anh (4,4) qua tung tang   -> moi tang dung 1 chu ky
// KB3  Dem so chu ky ma TAT CA cac tang cung lam viec
// KB4  Thoi gian mot luot quet: STREAM 784 + FLUSH 10 = 794 chu ky
// KB5  Doi chieu 4 x 576 diem ra voi phep tich chap tinh bang vong lap
//
// Quy uoc: moi thu duoc doc o suon xuong (giua chu ky).
// ============================================================================
module tb2_conv_stream;
    localparam W = 28, HW = 784, OW = 24, OHW = 576, CIN = 2, COUT = 4;

    reg clk = 0, rst_n = 0, start = 0;
    always #5 clk = ~clk;
    integer cyc = 0;
    always @(posedge clk) cyc = cyc + 1;

    // ---------------- Bo nho mo hinh, doc tre 1 chu ky ----------------------
    reg signed [15:0] act [0:CIN*HW-1], wgt [0:COUT*CIN*25-1], bia [0:COUT-1];
    reg signed [15:0] res [0:COUT*OHW-1];
    wire rd_en, w_en, b_en, wr_en, busy, done;
    wire [15:0] rd_a, w_a, b_a, wr_a;
    wire signed [15:0] wr_d;
    reg  [15:0] rd_d, w_d, b_d;  reg rd_v = 0, w_v = 0, b_v = 0;
    always @(posedge clk) begin
        rd_v <= rd_en; if (rd_en) rd_d <= act[rd_a];
        w_v  <= w_en;  if (w_en)  w_d  <= wgt[w_a];
        b_v  <= b_en;  if (b_en)  b_d  <= bia[b_a];
        if (wr_en) res[wr_a] <= wr_d;
    end

    wire p_load, p_vin, p_vout;  wire [1599:0] p_w;  wire [399:0] p_win;  wire [191:0] p_sum;
    Conv_Controller u_conv (
        .clk_i(clk), .rst_n_i(rst_n), .start_i(start), .width_i(6'd28), .height_i(6'd28),
        .cin_i(16'd2), .cout_i(16'd4), .busy_o(busy), .done_o(done),
        .rd_en_o(rd_en), .rd_addr_o(rd_a), .rd_data_i(rd_d), .rd_valid_i(rd_v),
        .weight_mem_rd_en_o(w_en), .weight_mem_rd_addr_o(w_a), .weight_mem_rd_data_i(w_d), .weight_mem_rd_valid_i(w_v),
        .bias_mem_rd_en_o(b_en), .bias_mem_rd_addr_o(b_a), .bias_mem_rd_data_i(b_d), .bias_mem_rd_valid_i(b_v),
        .wr_en_o(wr_en), .wr_addr_o(wr_a), .wr_data_o(wr_d),
        .pea_weight_load_o(p_load), .pea_weight_o(p_w), .pea_window_o(p_win), .pea_valid_o(p_vin),
        .pea_psum_i(p_sum), .pea_valid_i(p_vout));
    PEA_5x5 u_pea (.clk_i(clk), .rst_n_i(rst_n), .weight_load_i(p_load), .weight_i(p_w),
        .window_i(p_win), .valid_i(p_vin), .psum_o(p_sum), .valid_o(p_vout));

    // ---------------- Tin hieu valid cua 10 tang (tang 0..9) ----------------
    wire [4:0] tree_v = u_pea.u_bank_0.u_tree.valid_r;
    wire [9:0] st = { u_conv.accumulate_valid_r,          // 9  ghi psum
                      tree_v[4], tree_v[3], tree_v[2], tree_v[1], tree_v[0],  // 8..4 cay cong
                      u_pea.u_bank_0.product_valid_w[0],  // 3  PE
                      p_vin,                              // 2  cua so 5x5
                      rd_v,                               // 1  RAM tra du lieu
                      rd_en };                            // 0  phat dia chi

    // ---------------- May do ------------------------------------------------
    integer pass = -1, n_rd = 0, last_rd = -1, t_first = 0;
    integer t_tag [0:9], i, n_fail = 0, bad_addr = 0, rw_same = 0, run = 0, max_run = 0;
    integer tot_rd = 0, tot_gap = 0, tot_all = 0, tot_win = 0, n_stream = 0, n_flush = 0, scan;
    reg [2:0] st_d = 0;
    initial for (i = 0; i < 10; i = i + 1) t_tag[i] = -1;

    always @(negedge clk) if (rst_n) begin
        st_d <= u_conv.state_r;
        // --- KB1: dia chi co lien tuc khong
        if (rd_en) begin
            if (st_d != 3) begin pass = pass + 1; n_rd = 0; last_rd = -1; t_first = cyc; end
            if (last_rd >= 0 && cyc != last_rd + 1) tot_gap = tot_gap + 1;
            if (rd_a != pass*HW + n_rd) bad_addr = bad_addr + 1;
            last_rd = cyc; n_rd = n_rd + 1; tot_rd = tot_rd + 1;
        end
        // --- KB2: diem anh (4,4) = chi so 116 cua luot 0 mo ra cua so dau tien
        if (pass == 0) begin
            if (rd_en && rd_a == 116) t_tag[0] = cyc;
            if (t_tag[0] >= 0 && cyc == t_tag[0] + 1 && rd_v) t_tag[1] = cyc;
            for (i = 2; i < 10; i = i + 1) if (st[i] && t_tag[i] < 0) t_tag[i] = cyc;
            if (cyc >= t_first + 115 && cyc <= t_first + 128)
                $display("LOG %6d | %4d |  %b  |  %b  |  %b  |  %b  | %b %b %b %b %b |  %b", cyc - t_first,
                         rd_a, st[0], st[1], st[2], st[3], st[4], st[5], st[6], st[7], st[8], st[9]);
        end
        // --- KB3: tat ca 10 tang cung ban
        if (&st) tot_all = tot_all + 1;
        if (p_vout) begin tot_win = tot_win + 1; run = run + 1; if (run > max_run) max_run = run; end else run = 0;
        if (u_conv.accumulate_valid_r && p_vout && u_conv.accumulate_addr_r == u_conv.partial_sum_rd_addr_w) rw_same = rw_same + 1;
        // --- KB4: so chu ky FSM o trang thai STREAM (3) va FLUSH (4)
        if (u_conv.state_r == 3) n_stream = n_stream + 1;
        if (u_conv.state_r == 4) n_flush  = n_flush + 1;
    end

    task check(input ok); begin
        if (ok) $display("  => PASS\n"); else begin $display("  => FAIL\n"); n_fail = n_fail + 1; end end endtask

    // ---------------- Kich ban ----------------------------------------------
    integer seed = 5, c, o, y, x, r, k, err = 0;
    reg signed [47:0] acc;  reg signed [31:0] pr;
    initial begin
        for (i = 0; i < CIN*HW; i = i + 1)      act[i] = $random(seed) % 512;
        for (i = 0; i < COUT*CIN*25; i = i + 1) wgt[i] = $random(seed) % 256;
        for (i = 0; i < COUT; i = i + 1)        bia[i] = $random(seed) % 256;
        repeat (3) @(posedge clk); #1 rst_n = 1;
        @(posedge clk); #1 start = 1; @(posedge clk); #1 start = 0;
        $display("\nLOG chu ky | addr | phat | RAM | c.so | PE  | cong 1..5 | ghi psum   (quanh cua so dau tien)");
        wait (done); @(negedge clk);

        $display("\n[KB1] Phat dia chi doc diem anh");
        $display("  %0d dia chi trong %0d luot quet, chu ky trong giua cac dia chi: %0d, sai thu tu: %0d", tot_rd, pass+1, tot_gap, bad_addr);
        check(tot_rd == CIN*HW && tot_gap == 0 && bad_addr == 0);

        $display("[KB2] Diem anh (4,4), chi so 116, di qua tung tang");
        for (i = 0; i < 10; i = i + 1) $display("  tang %0d: chu ky %0d", i, t_tag[i] - t_tag[0]);
        c = 0; for (i = 0; i < 10; i = i + 1) if (t_tag[i] - t_tag[0] == i) c = c + 1;
        $display("  moi tang dung 1 chu ky: %0d/10 -> duong ong 10 tang", c);
        check(c == 10);

        $display("[KB3] Cac tang lam viec chong lap");
        $display("  so cua so ra: %0d (mong doi %0d), ra lien tuc toi da: %0d (= 1 hang)", tot_win, CIN*OHW, max_run);
        $display("  chu ky co du 10/10 tang cung ban: %0d (mong doi %0d)", tot_all, CIN*(OW*(OW-7)-2));
        $display("  psum vua doc vua ghi cung dia chi: %0d lan", rw_same);
        check(tot_win == CIN*OHW && max_run == OW && tot_all == CIN*(OW*(OW-7)-2) && rw_same == 0);

        $display("[KB4] Thoi gian mot luot quet");
        scan = (n_stream + n_flush) / CIN;
        $display("  STREAM %0d + FLUSH %0d = %0d chu ky / luot (mong doi %0d + 10)", n_stream/CIN, n_flush/CIN, scan, HW);
        $display("  neu tung cua so di het 10 tang roi moi toi cua so sau: %0d chu ky -> nhanh hon %0d.%02d lan", OHW*10, OHW*10/scan, (OHW*1000/scan)%100);
        check(n_stream == CIN*HW && n_flush == CIN*10);

        for (o = 0; o < COUT; o = o + 1) for (y = 0; y < OW; y = y + 1) for (x = 0; x < OW; x = x + 1) begin
            acc = 0;
            for (c = 0; c < CIN; c = c + 1) for (r = 0; r < 5; r = r + 1) for (k = 0; k < 5; k = k + 1) begin
                pr = act[c*HW + (y+r)*W + x+k] * wgt[(o*CIN+c)*25 + r*5+k];
                acc = acc + (pr >>> 8);
            end
            acc = acc + bia[o];
            if (acc > 32767) acc = 32767; if (acc < 0) acc = 0;
            if (res[o*OHW + y*OW + x] !== acc[15:0]) err = err + 1;
        end
        $display("[KB5] So voi tich chap tinh bang vong lap: %0d diem, sai %0d", COUT*OHW, err);
        check(err == 0);

        if (n_fail == 0) $display("TB2 KET QUA: PASS (5/5 kich ban)");
        else             $display("TB2 KET QUA: FAIL (%0d kich ban sai)", n_fail);
        $finish;
    end
endmodule
