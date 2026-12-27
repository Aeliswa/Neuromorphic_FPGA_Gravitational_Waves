`timescale 1ns/1ps

module tb_neuromorphic_gw_lif_integrated;

    reg clk = 0;
    reg rst = 0;
    reg start = 0;

    wire [2031:0] prediction_bus;
    wire [4:0] sample_idx;
    wire sample_done;
    wire done;

    wire [126:0] positive_spike_bus;
    wire [126:0] negative_spike_bus;

    wire [2031:0] positive_membrane_bus;
    wire [2031:0] negative_membrane_bus;

    integer samples_completed = 0;
    integer positive_total = 0;
    integer negative_total = 0;
    integer i;
    integer timeout_count = 0;
    integer trace_file;

    neuromorphic_gw_lif_integrated_optimized dut(
        .clk(clk),
        .rst(rst),
        .start(start),
        .prediction_bus(prediction_bus),
        .sample_idx(sample_idx),
        .sample_done(sample_done),
        .done(done),
        .positive_spike_bus(positive_spike_bus),
        .negative_spike_bus(negative_spike_bus),
        .positive_membrane_bus(positive_membrane_bus),
        .negative_membrane_bus(negative_membrane_bus)
    );

    always #5 clk = ~clk;

    always @(posedge clk) begin
        if (sample_done) begin
            #1;

            samples_completed = samples_completed + 1;

            $fdisplay(trace_file, "%h %h %h %h",
                positive_spike_bus,
                negative_spike_bus,
                positive_membrane_bus,
                negative_membrane_bus
            );

            for (i = 0; i < 127; i = i + 1) begin
                positive_total =
                    positive_total + positive_spike_bus[i];

                negative_total =
                    negative_total + negative_spike_bus[i];
            end

            $display(
                "Sample %0d: Positive=%0d Negative=%0d",
                samples_completed,
                $countones(positive_spike_bus),
                $countones(negative_spike_bus)
            );
        end
    end

    initial begin
        trace_file = $fopen(
            "Verification_Reports/ann_lif_integrated_top_trace.txt", "w"
        );

        if (trace_file == 0) begin
            $display("ERROR: Cannot open integration trace file.");
            $finish;
        end

        $dumpfile("Verification_Reports/neuromorphic_gw_lif_integrated.vcd");
        $dumpvars(0, tb_neuromorphic_gw_lif_integrated);

        rst = 1;
        repeat (3) @(posedge clk);

        @(negedge clk);
        rst = 0;
        start = 1;

        @(negedge clk);
        start = 0;

        while (!done && timeout_count < 500000) begin
            @(posedge clk);
            timeout_count = timeout_count + 1;
        end

        #10;

        $display("");
        $display("COMPLETE ANN–LIF INTEGRATION SUMMARY");
        $display("------------------------------------");
        $display("Samples completed: %0d", samples_completed);
        $display("Expected samples: 26");
        $display("Positive spikes: %0d", positive_total);
        $display("Negative spikes: %0d", negative_total);
        $display("Combined spikes: %0d",
                 positive_total + negative_total);
        $display("Controller done: %0b", done);
        $display("Clock cycles: %0d", timeout_count);

        $fclose(trace_file);

        if (done && samples_completed == 26) begin
            $display("RESULT: COMPLETE ANN–LIF EXECUTION PASS");
        end
        else begin
            $display("RESULT: INTEGRATION CHECK FAILED");
        end

        $finish;
    end

endmodule
