tb_second_layer.v

module tb_second_layer;

    reg clk;
    reg rst;
    reg start;
    reg [4:0] sample_idx;
    wire done;

    reg signed [15:0] reference_mem [0:831];

    integer i;
    integer errors;
    integer sample_errors;

    second_layer uut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .sample_idx(sample_idx),
        .done(done)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        rst = 1;
        start = 0;
        sample_idx = 0;
        errors = 0;

        $readmemh(
            "input_parameters/second_layer_reference.mem",
            reference_mem
        );

        #20;
        rst = 0;
        start = 1;

        for (i = 0; i < 26; i = i + 1) begin

            sample_idx = i;

            if (i > 0) begin
                rst = 1;
                #10;
                rst = 0;
                start = 1;
            end

            wait(done == 1);
            #1;

            sample_errors = 0;

            for (integer j = 0; j < 32; j = j + 1) begin
                if (uut.output_mem[j] !== reference_mem[i * 32 + j]) begin
                    sample_errors = sample_errors + 1;
                    errors = errors + 1;
                end
            end

            if (sample_errors == 0)
                $display("Sample %0d: PASS", i + 1);
            else
                $display("Sample %0d: FAIL (%0d mismatches)",
                         i + 1, sample_errors);

            start = 0;
        end

        $display("\nSECOND LAYER VERIFICATION SUMMARY");
        $display("---------------------------------");
        $display("Total samples: 26");
        $display("Total output comparisons: 832");
        $display("Failed comparisons: %0d", errors);

        if (errors == 0)
            $display("RESULT: ALL TESTS PASSED");
        else
            $display("RESULT: VERIFICATION FAILED");

        $finish;
    end

    initial begin
        #100000;
        $display("ERROR: Simulation timeout!");
        $finish;
    end

endmodule
