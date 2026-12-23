`timescale 1ns/1ps

module tb_lenet5_core;

    //-------------------------------------//
    //         Default Input Files         //
    //-------------------------------------//
    parameter DATA_DIR =
        "C:/SOC/SOC_UIT/LENET5_FINAL/LENET_5_DMA_PS_FINAL/train_model/outputs_q88";

    localparam [31:0] STIM_ROWS      = 32'd5653;
    localparam [31:0] TIMEOUT_CYCLES = 32'd500000;

    //-------------------------------------//
    //          Signal Declarations        //
    //-------------------------------------//
    reg clk_r;
    reg rst_n_r;
    reg wr_valid_r;
    reg rd_valid_r;

    // Core addresses are 128-bit row indices.
    reg  [18:0]  wr_addr_r;
    reg  [18:0]  rd_addr_r;
    reg  [127:0] wr_data_r;
    reg  [15:0]  strb_r;
    wire [127:0] rd_data_w;

    // Stimulus file addresses are byte offsets.
    reg [31:0]  file_addr_r;
    reg [15:0]  file_strb_r;
    reg [127:0] file_data_r;

    reg [15:0]  golden_r [0:9];
    reg [127:0] result_r;
    reg [15:0]  rtl_logit_r;
    reg [3:0]   pred_class_r;
    reg [15:0]  pred_score_r;
    reg [3:0]   golden_class_r;

    reg [31:0] fd_r;
    reg [31:0] rows_r;
    reg [31:0] index_r;
    reg [31:0] errors_r;
    reg [31:0] wait_cycles_r;

    // File functions can return -1.
    reg signed [31:0] scan_r;
    reg signed [31:0] char_r;

    reg [8*512-1:0] data_dir_r;
    reg [8*512-1:0] stim_path_r;
    reg [8*512-1:0] golden_path_r;

    //-------------------------------------//
    //          Core Instance              //
    //-------------------------------------//
    Lenet5_Core dut (
        .clk_i           (clk_r),
        .rst_n_i         (rst_n_r),

        .host_wr_valid_i (wr_valid_r),
        .host_wr_addr_i  (wr_addr_r),
        .host_wr_data_i  (wr_data_r),
        .host_wr_strb_i  (strb_r),

        .host_rd_valid_i (rd_valid_r),
        .host_rd_addr_i  (rd_addr_r),
        .host_rd_data_o  (rd_data_w)
    );

    //-------------------------------------//
    //           100 MHz Clock             //
    //-------------------------------------//
    initial clk_r = 1'b0;
    always #5 clk_r = ~clk_r;

    //-------------------------------------//
    //       Host Writes and Inference     //
    //-------------------------------------//
    initial begin
        rst_n_r       = 1'b0;
        wr_valid_r    = 1'b0;
        rd_valid_r    = 1'b0;
        wr_addr_r     = 19'd0;
        rd_addr_r     = 19'd0;
        wr_data_r     = 128'd0;
        strb_r        = 16'd0;
        rows_r        = 32'd0;
        errors_r      = 32'd0;
        wait_cycles_r = 32'd0;

        //-------------------------------------//
        //          Resolve File Paths         //
        //-------------------------------------//
        if (!$value$plusargs("DATA_DIR=%s", data_dir_r))
            data_dir_r = DATA_DIR;

        if (!$value$plusargs("STIM=%s", stim_path_r))
            stim_path_r = {data_dir_r, "/core_writes.txt"};

        if (!$value$plusargs("GOLD=%s", golden_path_r))
            golden_path_r = {data_dir_r, "/golden_logits.hex"};

        //-------------------------------------//
        //          Read Golden Logits         //
        //-------------------------------------//
        fd_r = $fopen(golden_path_r, "r");
        if (fd_r == 0) begin
            $display("FAIL: cannot open %0s", golden_path_r);
            $finish;
        end

        index_r = 0;
        while (index_r < 10) begin
            scan_r = $fscanf(fd_r, "%h", golden_r[index_r]);

            if ((scan_r != 1) || (^golden_r[index_r] === 1'bx)) begin
                $display("FAIL: invalid golden logit at index %0d", index_r);
                $finish;
            end

            index_r = index_r + 1'b1;
        end
        $fclose(fd_r);

        //-------------------------------------//
        //          Open Stimulus File         //
        //-------------------------------------//
        fd_r = $fopen(stim_path_r, "r");
        if (fd_r == 0) begin
            $display("FAIL: cannot open %0s", stim_path_r);
            $finish;
        end

        repeat (4) @(negedge clk_r);
        rst_n_r = 1'b1;

        //-------------------------------------//
        //      Load Weights, Bias and Image   //
        //-------------------------------------//
        while (rows_r < STIM_ROWS) begin
            scan_r = $fscanf(fd_r, "%h %h %h",
                             file_addr_r, file_strb_r, file_data_r);

            if (scan_r != 3) begin
                $display("FAIL: stimulus row %0d, expected 3 fields, got %0d",
                         rows_r + 1'b1, scan_r);
                $finish;
            end

            if ((^{file_addr_r, file_strb_r, file_data_r} === 1'bx) ||
                (file_addr_r[3:0] != 4'b0000) ||
                (file_addr_r[31:23] != 0)) begin
                $display("FAIL: invalid stimulus row %0d, address=%h",
                         rows_r + 1'b1, file_addr_r);
                $finish;
            end

            // Drive before the rising edge that accepts the write.
            @(negedge clk_r);
            wr_valid_r = 1'b1;
            wr_addr_r  = file_addr_r[22:4];
            wr_data_r  = file_data_r;
            strb_r     = file_strb_r;

            @(posedge clk_r);
            rows_r = rows_r + 1'b1;
        end

        // After the last record, allow spaces, tabs, CR and LF.
        // $fgetc returns -1 at EOF. char_r is signed.
        char_r = $fgetc(fd_r);
        while ((char_r == 32) || (char_r == 9) ||
               (char_r == 13) || (char_r == 10)) begin
            char_r = $fgetc(fd_r);
        end

        if (char_r != -1) begin
            $display("FAIL: unexpected data after stimulus row %0d", rows_r);
            $finish;
        end

        $fclose(fd_r);

        //-------------------------------------//
        //        Start Core for One Edge      //
        //-------------------------------------//
        @(negedge clk_r);
        wr_valid_r = 1'b1;
        wr_addr_r  = 19'h00000;
        wr_data_r  = 128'd1;
        strb_r     = 16'h0001;

        @(negedge clk_r);
        wr_valid_r = 1'b0;
        wr_addr_r  = 19'd0;
        wr_data_r  = 128'd0;
        strb_r     = 16'd0;

        //-------------------------------------//
        //            Wait for Done            //
        //-------------------------------------//
        rd_valid_r = 1'b1;
        rd_addr_r  = 19'h00000;
        #1;

        // Status bit 1 is done, bit 0 is busy.
        while ((rd_data_w[1:0] !== 2'b10) &&
               (wait_cycles_r < TIMEOUT_CYCLES)) begin
            @(negedge clk_r);
            #1;
            wait_cycles_r = wait_cycles_r + 1'b1;
        end

        if (rd_data_w[1:0] !== 2'b10) begin
            $display("FAIL: timeout, status=%h", rd_data_w);
            $finish;
        end

        //-------------------------------------//
        //          Read Prediction            //
        //-------------------------------------//
        @(negedge clk_r);
        rd_addr_r = 19'h00001;
        #1;

        pred_class_r = rd_data_w[19:16];
        pred_score_r = rd_data_w[15:0];

        $display("Prediction: class=%d score=%h",
                 pred_class_r, pred_score_r);

        //-------------------------------------//
        //          Compare All Logits         //
        //-------------------------------------//
        index_r        = 0;
        golden_class_r = 0;

        while (index_r < 10) begin
            @(negedge clk_r);

            if (index_r < 8)
                rd_addr_r = 19'h00010;
            else
                rd_addr_r = 19'h00011;

            #1;
            result_r    = rd_data_w;
            rtl_logit_r = result_r[index_r[2:0]*16 +: 16];

            if (rtl_logit_r !== golden_r[index_r])
                errors_r = errors_r + 1'b1;

            if ($signed(golden_r[index_r]) >
                $signed(golden_r[golden_class_r]))
                golden_class_r = index_r[3:0];

            $display("digit %d: RTL=%h golden=%h",
                     index_r, rtl_logit_r, golden_r[index_r]);

            index_r = index_r + 1'b1;
        end

        //-------------------------------------//
        //             Final Result            //
        //-------------------------------------//
        if (errors_r != 0)
            $display("FAIL: %d mismatches", errors_r);
        else if ((pred_class_r !== golden_class_r) ||
                 (pred_score_r !== golden_r[golden_class_r]))
            $display("FAIL: prediction mismatch, expected class=%d score=%h",
                     golden_class_r, golden_r[golden_class_r]);
        else
            $display("PASS: all 10 logits match");

        $finish;
    end

endmodule