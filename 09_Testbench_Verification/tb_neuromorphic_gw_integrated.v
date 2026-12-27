
module tb_neuromorphic_gw_integrated;

    reg clk = 0;
    reg rst = 1;
    reg start = 0;

    wire [2031:0] prediction_bus;
    wire [4:0] sample_idx;
    wire sample_done;
    wire done;

    integer completed_samples;
    integer output_file;
    integer i;
    integer cycle_count;

    neuromorphic_gw_integrated dut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .prediction_bus(prediction_bus),
        .sample_idx(sample_idx),
        .sample_done(sample_done),
        .done(done)
    );

    always #5 clk = ~clk;

    initial begin
        completed_samples = 0;
        cycle_count = 0;

        output_file = $fopen(
            "Verification_Reports/integrated_predictions.mem",
            "w"
        );

        if (output_file == 0) begin
            $display("ERROR: Cannot create prediction file");
            $finish;
        end

        $display("THREE-LAYER END-TO-END TEST");
        $display("---------------------------");

        repeat (4) @(negedge clk);
        rst = 0;

        @(negedge clk);
        start = 1;

        @(negedge clk);
        start = 0;

        while (!done && cycle_count < 1000000) begin
            @(negedge clk);
            cycle_count = cycle_count + 1;

            if (sample_done) begin
                completed_samples = completed_samples + 1;

                $display(
                    "Sample %0d completed",
                    sample_idx
                );

                for (i = 0; i < 127; i = i + 1) begin
                    $fdisplay(
                        output_file,
                        "%04h",
                        prediction_bus[i*16 +: 16]
                    );
                end
            end
        end

        $fclose(output_file);

        $display("---------------------------");
        $display("Completed samples: %0d", completed_samples);
        $display("Clock cycles: %0d", cycle_count);
        $display("Controller done: %0d", done);

        if (done && completed_samples == 26)
            $display("RESULT: 26-SAMPLE EXECUTION PASS");
        else
            $display("RESULT: TEST FAILED OR TIMED OUT");

        $finish;
    end

endmodule
