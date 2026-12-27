
`timescale 1ns/1ps

module tb_lif_neuron_stress;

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
                $display("FAIL: %0s | Membrane=%0d Spike=%b",
                         test_name, membrane_potential, spike);
            end
        end
    endtask

    task reset_neuron;
        begin
            @(negedge clk);
            rst = 1;
            enable = 0;
            input_current = 0;
            #1;
            check(membrane_potential == 0 && spike == 0,
                  "Stress reset");
            @(negedge clk);
            rst = 0;
        end
    endtask

    task apply_input;
        input signed [15:0] current;
        input signed [15:0] expected_membrane;
        input expected_spike;
        input [200*8-1:0] test_name;
        begin
            @(negedge clk);
            enable = 1;
            input_current = current;
            @(posedge clk);
            #1;
            check(
                membrane_potential == expected_membrane &&
                spike == expected_spike,
                test_name
            );
        end
    endtask

    initial begin
        $display("LIF NEURON NUMERICAL STRESS TEST");
        $display("--------------------------------");

        reset_neuron();

        // Positive current and leakage
        apply_input(1024, 1024, 0, "Positive current step 1");
        apply_input(1024, 1920, 0, "Positive current step 2");
        apply_input(1024, 2704, 0, "Positive current step 3");
        apply_input(1024, 3390, 0, "Positive current step 4");

        reset_neuron();

        // Negative current and leakage
        apply_input(-1024, -1024, 0, "Negative current step 1");
        apply_input(-1024, -1920, 0, "Negative current step 2");
        apply_input(-1024, -2704, 0, "Negative current step 3");
        apply_input(-1024, -3390, 0, "Negative current step 4");

        reset_neuron();

        // Repeated threshold firing
        apply_input(2048, 2048, 0, "Repeated firing step 1");
        apply_input(2048, 3840, 0, "Repeated firing step 2");
        apply_input(2048, 0, 1, "Repeated firing step 3");
        apply_input(2048, 2048, 0, "Repeated firing step 4");
        apply_input(2048, 3840, 0, "Repeated firing step 5");
        apply_input(2048, 0, 1, "Repeated firing step 6");

        reset_neuron();

        // Maximum positive input
        apply_input(32767, 0, 1, "Maximum positive input");

        reset_neuron();

        // Maximum negative input and lower saturation
        apply_input(-32768, -32768, 0, "Maximum negative input");
        apply_input(-32768, -32768, 0, "Negative saturation boundary");

        reset_neuron();

        // Zero current
        apply_input(0, 0, 0, "Zero current step 1");
        apply_input(0, 0, 0, "Zero current step 2");

        // Disabled neuron must retain its state
        @(negedge clk);
        enable = 0;
        input_current = 32767;
        @(posedge clk);
        #1;
        check(membrane_potential == 0 && spike == 0,
              "Disabled neuron holds state");

        $display("--------------------------------");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("RESULT: %s",
                 failed == 0 ? "ALL TESTS PASSED" : "TESTS FAILED");

        $finish;
    end

endmodule
