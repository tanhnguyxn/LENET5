`timescale 1ns/1ps
// ============================================================================
// TB3 - CHUNG MINH LOP FC NAP TRUOC (PREFETCH) CHONG LAP VOI PEA
//   DUT: FC_Controller (co Parallel_Data_Loader) + PEA_5x5
//   Cau hinh giong nhom dau cua FC1: 256 dau vao, 4 no-ron -> 11 khoi 25.
//
// KB1  Bo nap khoi k+1 khoi dong NGAY chu ky PEA nhan khoi k
// KB2  Khi PEA dang tinh khoi k, bo nap da ghi de thanh ghi cua no,
//      nhung trong so trong PE khong doi  -> chong lap an toan
// KB3  Chu ky moi khoi: 105 (nap truoc) so voi 111 (PEA tinh xong moi nap)
// KB4  Doi chieu 4 no-ron voi phep nhan ma tran tinh bang vong lap
//
// Luu y: day la chong lap 2 cong doan (nap | tinh), KHONG phai II = 1.
// PEA phai cho vi moi khoi can 100 trong so moi ma RAM chi doc 1 tu/chu ky.
// ============================================================================
module tb3_fc_prefetch;
    localparam NI = 256, NO = 4, NK = 11;

    reg clk = 0, rst_n = 0, start = 0;
    always #5 clk = ~clk;
    integer cyc = 0;
    always @(posedge clk) cyc = cyc + 1;

    reg signed [15:0] act [0:NI-1], wgt [0:NO*NI-1], bia [0:NO-1], res [0:NO-1];
    wire rd_en, w_en, b_en, wr_en, busy, done;
    wire [15:0] rd_a, w_a, b_a, wr_a;  wire signed [15:0] wr_d;
    reg  [15:0] rd_d, w_d, b_d;  reg rd_v = 0, w_v = 0, b_v = 0;
    always @(posedge clk) begin
        rd_v <= rd_en; if (rd_en) rd_d <= act[rd_a];
        w_v  <= w_en;  if (w_en)  w_d  <= wgt[w_a];
        b_v  <= b_en;  if (b_en)  b_d  <= bia[b_a];
        if (wr_en) res[wr_a] <= wr_d;
    end

    wire p_load, p_vin, p_vout;  wire [1599:0] p_w;  wire [399:0] p_win;  wire [191:0] p_sum;
    FC_Controller u_fc (
        .clk_i(clk), .rst_n_i(rst_n), .start_i(start), .inputs_i(16'd256), .outputs_i(16'd4),
        .relu_enable_i(1'b0), .busy_o(busy), .done_o(done),
        .rd_en_o(rd_en), .rd_addr_o(rd_a), .rd_data_i(rd_d), .rd_valid_i(rd_v),
        .weight_mem_rd_en_o(w_en), .weight_mem_rd_addr_o(w_a), .weight_mem_rd_data_i(w_d), .weight_mem_rd_valid_i(w_v),
        .bias_mem_rd_en_o(b_en), .bias_mem_rd_addr_o(b_a), .bias_mem_rd_data_i(b_d), .bias_mem_rd_valid_i(b_v),
        .wr_en_o(wr_en), .wr_addr_o(wr_a), .wr_data_o(wr_d),
        .pea_weight_load_o(p_load), .pea_weight_o(p_w), .pea_window_o(p_win), .pea_valid_o(p_vin),
        .pea_psum_i(p_sum), .pea_valid_i(p_vout));
    PEA_5x5 u_pea (.clk_i(clk), .rst_n_i(rst_n), .weight_load_i(p_load), .weight_i(p_w),
        .window_i(p_win), .valid_i(p_vin), .psum_o(p_sum), .valid_o(p_vout));

    // ---------------- May do ------------------------------------------------
    wire signed [15:0] pe_w0 = u_pea.u_bank_0.u_pe_0.weight_r;   // trong so dang nam trong PE 0
    integer k = 0, t_send = 0, t_prev = -1, per_ok = 0, start_same = 0, overlap = 0, pe_chg = 0, ldr_chg = 0;
    integer t_busy0 = 0, t_busy1 = 0, n_fail = 0;
    reg in_pea = 0;  reg signed [15:0] w_hold;
    always @(negedge clk) if (rst_n) begin
        if (p_vin) begin                                  // PEA nhan khoi k
            if (u_fc.loader_start_w) start_same = start_same + 1;
            if (t_prev >= 0 && cyc - t_prev == 105) per_ok = per_ok + 1;
            $display("  khoi %2d: PEA nhan o chu ky %5d%s | bo nap khoi dong cung luc: %0d", k+1, cyc - t_busy0,
                     t_prev < 0 ? "       " : cyc - t_prev == 105 ? " (+105)" : " (sai) ", u_fc.loader_start_w);
            t_prev = cyc; in_pea = 1; w_hold = pe_w0; k = k + 1;
        end else if (in_pea) begin                        // PEA dang tinh
            if (u_fc.u_loader.active_r) overlap = overlap + 1;
            if (pe_w0 !== w_hold) pe_chg = pe_chg + 1;
            if (u_fc.weights_w[15:0] !== pe_w0) ldr_chg = ldr_chg + 1;
            if (p_vout) in_pea = 0;
        end
        if (busy && t_busy0 == 0) t_busy0 = cyc;
        if (busy) t_busy1 = cyc;
    end

    task check(input ok); begin
        if (ok) $display("  => PASS\n"); else begin $display("  => FAIL\n"); n_fail = n_fail + 1; end end endtask

    integer seed = 9, i, o, err = 0;  reg signed [47:0] acc;  reg signed [31:0] pr;
    initial begin
        for (i = 0; i < NI; i = i + 1)    act[i] = $random(seed) % 512;
        for (i = 0; i < NO*NI; i = i + 1) wgt[i] = $random(seed) % 256;
        for (i = 0; i < NO; i = i + 1)    bia[i] = $random(seed) % 256;
        repeat (3) @(posedge clk); #1 rst_n = 1;
        @(posedge clk); #1 start = 1; @(posedge clk); #1 start = 0;
        $display("\n[KB1] Bo nap khoi k+1 khoi dong cung chu ky PEA nhan khoi k");
        wait (done); @(negedge clk);
        $display("  so khoi: %0d, khoi dong cung luc: %0d/%0d", k, start_same, NK-1);
        check(k == NK && start_same == NK-1);

        $display("[KB2] Chong lap co an toan khong");
        $display("  chu ky ma bo nap va PEA cung lam viec     : %0d (= %0d khoi x 6)", overlap, NK-1);
        $display("  chu ky ma thanh ghi bo nap da khac PE     : %0d", ldr_chg);
        $display("  so lan trong so trong PE bi doi giua chung: %0d", pe_chg);
        check(overlap == (NK-1)*6 && ldr_chg > 0 && pe_chg == 0);

        $display("[KB3] Thoi gian moi khoi");
        $display("  nap truoc      : 105 chu ky/khoi, dung %0d/%0d khoang", per_ok, NK-1);
        $display("  khong nap truoc: 111 chu ky/khoi (do rieng khi sua FC_Controller cho nap sau pea_valid)");
        $display("  ca nhom do duoc: %0d chu ky (cong thuc 105 x 11 + 11 = 1166)", t_busy1 - t_busy0 + 1);
        check(per_ok == NK-1 && t_busy1 - t_busy0 + 1 == 1166);

        for (o = 0; o < NO; o = o + 1) begin
            acc = 0;
            for (i = 0; i < NI; i = i + 1) begin pr = act[i] * wgt[o*NI+i]; acc = acc + (pr >>> 8); end
            acc = acc + bia[o];
            if (acc > 32767) acc = 32767; if (acc < -32768) acc = -32768;
            if (res[o] !== acc[15:0]) err = err + 1;
            if (o == 0) $display("[KB4] Doi chieu ket qua");
            $display("  no-ron %0d: RTL = %0d, vong lap = %0d", o, res[o], acc);
        end
        check(err == 0);

        if (n_fail == 0) $display("TB3 KET QUA: PASS (4/4 kich ban)");
        else             $display("TB3 KET QUA: FAIL (%0d kich ban sai)", n_fail);
        $finish;
    end
endmodule
