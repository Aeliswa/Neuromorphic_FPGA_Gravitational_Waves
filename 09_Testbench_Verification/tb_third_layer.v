
module tb_third_layer;

    reg clk = 0;
    reg rst = 0;
    reg start = 0;
    reg [4:0] sample_idx = 0;
    wire done;

    integer sample;
    integer neuron;
    integer failures = 0;
    integer comparisons = 0;

    reg signed [15:0] reference_mem [0:3301];

    third_layer dut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .sample_idx(sample_idx),
        .done(done)
    );

    always #5 clk = ~clk;

    initial begin

        $readmemh(
            "input_parameters/third_layer_reference.mem",
            reference_mem
        );

        for (sample = 0; sample < 26; sample = sample + 1) begin

            @(negedge clk);
            rst = 1;
            start = 0;
            sample_idx = sample;

            @(negedge clk);
            rst = 0;
            start = 1;

            wait(done == 1'b1);
            @(negedge clk);
            start = 0;

            for (neuron = 0; neuron < 127; neuron = neuron + 1) begin

                comparisons = comparisons + 1;

                if (dut.output_mem[neuron] !==
                    reference_mem[sample * 127 + neuron]) begin

                    failures = failures + 1;

                    if (failures <= 10)
                        $display(
                            "FAIL Sample %0d Neuron %0d: RTL=%h REF=%h",
                            sample + 1,
                            neuron,
                            dut.output_mem[neuron],
                            reference_mem[sample * 127 + neuron]
                        );
                end
            end

            $display(
                "Sample %0d: %s",
                sample + 1,
                "VERIFICATION COMPLETED"
            );

        end

        $display("\nTHIRD-LAYER VERIFICATION SUMMARY");
        $display("--------------------------------");
        $display("Total samples: 26");
        $display("Total comparisons: %0d", comparisons);
        $display("Failed comparisons: %0d", failures);

        if (failures == 0)
            $display("RESULT: ALL TESTS PASSED");
        else
            $display("RESULT: VERIFICATION FAILED");

        $finish;
    end

    initial begin
        #2000000;
        $display("ERROR: Simulation timeout");
        $finish;
    end

endmodule
