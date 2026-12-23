`timescale 1ns/1ps
// Testbench don gian kiem tra pipeline Conv: Line_Buffer_5x5 -> PEA_5x5
// - Moi chu ky dua 1 pixel vao (anh 28x28, pixel = chi so 0..783)
// - Bank 0 co 25 weight = 1.0 (0x0100) nen ket qua = tong 25 pixel trong cua so
// - In bang valid tung tang quanh cua so dau tien, kiem tra do tre va gia tri
module tb_pipeline_simple;

    reg clk = 0, rst_n = 0;
    always #5 clk = ~clk;

    reg         clear = 0, valid_in = 0, w_load = 0;
    reg  [15:0] pixel = 0;
    reg  [100*16-1:0] weights;
    wire [25*16-1:0]  window;
    wire        lb_valid, pea_valid;
    wire [4*48-1:0] psum;

    Line_Buffer_5x5 #(.DATA_WIDTH(16), .MAX_WIDTH(28)) u_lb (
        .clk_i(clk), .rst_n_i(rst_n), .clear_i(clear), .width_i(6'd28),
        .pixel_i(pixel), .valid_i(valid_in), .window_o(window), .valid_o(lb_valid));

    PEA_5x5 #(.DATA_WIDTH(16), .FRAC_BITS(8), .ACC_WIDTH(48)) u_pea (
        .clk_i(clk), .rst_n_i(rst_n), .weight_load_i(w_load), .weight_i(weights),
        .window_i(window), .valid_i(lb_valid), .psum_o(psum), .valid_o(pea_valid));

    wire pe_valid = u_pea.u_bank_0.product_valid_w[0];

    integer i, cyc = 0, t_in = -1, t_out = -1, n_out = 0, err = 0, y, x;
    reg signed [47:0] expect;

    always @(posedge clk) cyc <= cyc + 1;

    // In bang valid quanh cua so dau tien (pixel 116 = hang 4, cot 4)
    always @(posedge clk) if (cyc >= 120 && cyc <= 133)
        $display("%5d | %5d  | %8b | %8b | %8b", cyc, pixel, lb_valid, pe_valid, pea_valid);

    // Ghi lai do tre va kiem tra gia tri dau ra
    always @(posedge clk) begin
        if (valid_in && pixel == 116 && t_in < 0) t_in = cyc;
        if (pea_valid) begin
            if (t_out < 0) t_out = cyc;
            y = n_out / 24; x = n_out % 24;
            expect = 25*(28*y + x) + 1450;       // tong 25 pixel cua cua so (y,x)
            if ($signed(psum[47:0]) !== expect) begin
                err = err + 1;
                if (err <= 5) $display("SAI (y=%0d,x=%0d): got %0d, exp %0d", y, x, $signed(psum[47:0]), expect);
            end
            n_out = n_out + 1;
        end
    end

    initial begin
        // Bank 0: 25 weight = 1.0; bank 1..3 = 0
        weights = 0;
        for (i = 0; i < 25; i = i + 1) weights[i*16 +: 16] = 16'h0100;

        repeat (2) @(posedge clk); rst_n = 1;
        @(negedge clk) w_load = 1;
        @(negedge clk) w_load = 0;
        @(negedge clk) clear = 1;
        @(negedge clk) clear = 0;

        $display(" cyc  | pixel  | LB valid | PE valid | Tree out");
        for (i = 0; i < 784; i = i + 1) begin
            @(negedge clk); pixel = i; valid_in = 1;
        end
        @(negedge clk) valid_in = 0;
        repeat (10) @(posedge clk);

        $display("\nDo tre pixel (4,4) vao -> tong ra: %0d chu ky (mong doi 7 = LB 1 + PE 1 + tree 5)", t_out - t_in);
        $display("So cua so ra: %0d (mong doi 576), so gia tri sai: %0d", n_out, err);
        if (t_out - t_in == 7 && n_out == 576 && err == 0) $display("KET QUA: PASS");
        else                                              $display("KET QUA: FAIL");
        $finish;
    end
endmodule
