
`timescale 1ns/1ps

module tb_lif_neuron;

    reg clk = 0;
    reg rst = 0;
    reg enable = 0;
    reg signed [15:0] input_current = 0;

    wire spike;
    wire signed [15:0] membrane_potential;

    integer passed = 0;
    integer failed = 0;

    lif_neuron_optimized dut (
        .clk(clk),
        .rst(rst),
        .enable(enable),
        .input_current(input_current),
        .spike(spike),
        .membrane_potential(membrane_potential)
    );

    always #5 clk = ~clk;

    task check;
        input condition;
        input [200*8-1:0] test_name;
        begin
            if (condition) begin
                passed = passed + 1;
                $display("PASS: %0s", test_name);
            end else begin
                failed = failed + 1;
                $display("FAIL: %0s", test_name);
            end
        end
    endtask

    initial begin
        $display("LIF NEURON VERIFICATION");
        $display("-----------------------");

        // Asynchronous reset
        #1 rst = 1;
        #1;
        check(membrane_potential == 0 && spike == 0,
              "Asynchronous reset");

        #8 rst = 0;
        enable = 1;
        input_current = 16'sd2048; // 0.5 Q4.12

        // First integration: 0.5
        @(posedge clk); #1;
        check(membrane_potential == 2048 && spike == 0,
              "First membrane integration");

        // Second integration: 0.875*0.5 + 0.5 = 0.9375
        @(negedge clk);
        input_current = 16'sd2048;
        @(posedge clk); #1;
        check(membrane_potential == 3840 && spike == 0,
              "Leakage and integration");

        // Third integration crosses threshold
        @(negedge clk);
        input_current = 16'sd2048;
        @(posedge clk); #1;
        check(spike == 1 && membrane_potential == 0,
              "Threshold firing and membrane reset");

        // Spike should return low on next enabled cycle
        @(posedge clk); #1;
        check(spike == 0,
              "Single-cycle spike pulse");

        // Reset test
        @(negedge clk);
        rst = 1;
        #1;
        check(membrane_potential == 0 && spike == 0,
              "Reset after activity");

        rst = 0;
        enable = 0;

        $display("-----------------------");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("RESULT: %s",
                 failed == 0 ? "ALL TESTS PASSED" : "TESTS FAILED");

        $finish;
    end

endmodule
