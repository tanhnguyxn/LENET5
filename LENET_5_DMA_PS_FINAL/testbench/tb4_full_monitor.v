`timescale 1ns/1ps
// ============================================================================
// TB4 - DEM HOAT DONG PIPELINE TREN TOAN CHIP, TRONG SO VA ANH THAT
//   Module nay goi lai tb_lenet5_core.v (testbench toan mach co san: nap trong
//   so, bias, anh so 7 roi START) va chi QUAN SAT tin hieu ben trong Lenet5_Core.
//   Top = tb4_full_monitor. Neu khong mo duoc file du lieu, sua DATA_DIR duoi day.
//
// KB1  CONV1, CONV2: trong STREAM, moi chu ky deu co dia chi doc (0 chu ky trong)
// KB2  So vector vao PEA cua tung lop dung ly thuyet; tong 3135
// KB3  Moi vector vao PEA deu ra sau dung 6 chu ky, khong mat vector nao
// KB4  Tong so chu ky busy = 71292
// ============================================================================
module tb4_full_monitor;
    parameter DATA_DIR = "C:/SOC/SOC_FINAL/LENET_5_DMA_PS_FINAL/train_model/outputs_q88";
    tb_lenet5_core #(.DATA_DIR(DATA_DIR)) u_tb ();

    `define ENG u_tb.dut.u_engine

    wire       clk    = u_tb.clk_r;
    wire       busy   = `ENG.state_r != 0;
    wire [2:0] stage  = `ENG.stage_r;                 // 0 CONV1 .. 6 FC3
    wire       stream = `ENG.u_conv.state_r == 3;
    wire       pin    = `ENG.u_pea.valid_i;
    wire       pout   = `ENG.u_pea.valid_o;

    integer s, n_fail = 0, tin = 0, tout = 0, bad = 0, total = 0;
    integer n_stream [0:7], n_addr [0:7], n_vec [0:7], n_cyc [0:7], need [0:7];
    reg [5:0] dly = 0;  reg was_busy = 0;
    initial begin
        for (s = 0; s < 8; s = s + 1) begin n_stream[s] = 0; n_addr[s] = 0; n_vec[s] = 0; n_cyc[s] = 0; need[s] = 0; end
        need[0] = 2*576;  need[2] = 4*6*64;           // CONV: nhom x kenh vao x cua so
        need[4] = 30*11;  need[5] = 21*5;  need[6] = 3*4;   // FC: nhom x khoi
    end

    task check(input ok); begin
        if (ok) $display("  => PASS\n"); else begin $display("  => FAIL\n"); n_fail = n_fail + 1; end end endtask

    always @(negedge clk) begin
        if (busy) begin total = total + 1; n_cyc[stage] = n_cyc[stage] + 1; end
        if (stream) begin
            n_stream[stage] = n_stream[stage] + 1;
            if (`ENG.u_conv.rd_en_o) n_addr[stage] = n_addr[stage] + 1;
        end
        if (pin)  begin n_vec[stage] = n_vec[stage] + 1; tin = tin + 1; end
        if (pout) tout = tout + 1;
        if (u_tb.rst_n_r && pout !== dly[5]) bad = bad + 1;   // ra phai trung mau vao tre 6
        dly = u_tb.rst_n_r ? {dly[4:0], pin} : 6'd0;
        if (was_busy && !busy) report;
        was_busy = busy;
    end

    task report; begin
        $display("\n[KB1] Trang thai STREAM cua hai lop CONV");
        $display("  CONV1: %0d chu ky, %0d dia chi, chu ky trong %0d", n_stream[0], n_addr[0], n_stream[0]-n_addr[0]);
        $display("  CONV2: %0d chu ky, %0d dia chi, chu ky trong %0d", n_stream[2], n_addr[2], n_stream[2]-n_addr[2]);
        check(n_addr[0] == 2*784 && n_stream[0] == n_addr[0] && n_addr[2] == 24*144 && n_stream[2] == n_addr[2]);

        $display("[KB2] So vector 25 phan tu vao PEA (moi vector = 100 phep nhan)");
        for (s = 0; s < 7; s = s + 1) if (need[s] != 0)
            $display("  lop %0d: %4d vector / %5d chu ky (mong doi %4d vector)", s, n_vec[s], n_cyc[s], need[s]);
        $display("  tong : %4d vector", tin);
        check(tin == 3135 && n_vec[0] == need[0] && n_vec[2] == need[2] && n_vec[4] == need[4]
              && n_vec[5] == need[5] && n_vec[6] == need[6] && n_vec[1] == 0 && n_vec[3] == 0);

        $display("[KB3] Do tre PEA tren toan mach");
        $display("  vao %0d, ra %0d, so chu ky lech khoi do tre 6: %0d", tin, tout, bad);
        check(tin == tout && bad == 0);

        $display("[KB4] Tong so chu ky busy: %0d (mong doi 71292)", total);
        check(total == 71292);

        if (n_fail == 0) $display("TB4 KET QUA: PASS (4/4 kich ban)");
        else             $display("TB4 KET QUA: FAIL (%0d kich ban sai)", n_fail);
    end endtask
endmodule
