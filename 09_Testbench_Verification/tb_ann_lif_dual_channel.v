`timescale 1ns/1ps

module tb_ann_lif_dual_channel;

    reg clk = 0;
    reg rst = 0;
    reg sample_valid = 0;

    reg [2031:0] prediction_bus = 0;

    wire [126:0] positive_spike_bus;
    wire [126:0] negative_spike_bus;

    wire [2031:0] positive_membrane_bus;
    wire [2031:0] negative_membrane_bus;

    reg [15:0] prediction_memory [0:3301];

    integer sample_index;
    integer neuron_index;
    integer positive_count;
    integer negative_count;
    integer total_positive;
    integer total_negative;
    integer address;
    integer trace_file;

    ann_lif_dual_channel dut (
        .clk(clk),
        .rst(rst),
        .sample_valid(sample_valid),
        .prediction_bus(prediction_bus),
        .positive_spike_bus(positive_spike_bus),
        .negative_spike_bus(negative_spike_bus),
        .positive_membrane_bus(positive_membrane_bus),
        .negative_membrane_bus(negative_membrane_bus)
    );

    always #5 clk = ~clk;

    initial begin
        $readmemh("input_parameters/ann_lif_predictions.mem",
                  prediction_memory);

        total_positive = 0;
        total_negative = 0;

        $dumpfile("Verification_Reports/ann_lif_dual_channel.vcd");
        $dumpvars(0, tb_ann_lif_dual_channel);

        trace_file = $fopen(
            "Verification_Reports/ann_lif_rtl_trace.txt", "w"
        );

        if (trace_file == 0)
            $fatal(1, "Cannot create RTL trace file");

        rst = 1;
        repeat (2) @(posedge clk);
        @(negedge clk);
        rst = 0;

        for (sample_index = 0; sample_index < 26;
             sample_index = sample_index + 1) begin

            for (neuron_index = 0; neuron_index < 127;
                 neuron_index = neuron_index + 1) begin

                address = sample_index * 127 + neuron_index;

                prediction_bus[neuron_index*16 +: 16] =
                    prediction_memory[address];
            end

            @(negedge clk);
            sample_valid = 1;

            @(posedge clk);
            #1;

            positive_count = 0;
            negative_count = 0;

            for (neuron_index = 0; neuron_index < 127;
                 neuron_index = neuron_index + 1) begin

                positive_count = positive_count +
                    positive_spike_bus[neuron_index];

                negative_count = negative_count +
                    negative_spike_bus[neuron_index];
            end

            total_positive = total_positive + positive_count;
            total_negative = total_negative + negative_count;

            $fdisplay(trace_file, "%h %h %h %h",
                positive_spike_bus,
                negative_spike_bus,
                positive_membrane_bus,
                negative_membrane_bus
            );

            $display("Sample %0d: Positive=%0d Negative=%0d",
                     sample_index, positive_count, negative_count);

            @(negedge clk);
            sample_valid = 0;
        end

        $display("");
        $display("DUAL-CHANNEL ANN–LIF SIMULATION SUMMARY");
        $display("---------------------------------------");
        $display("Samples processed: %0d", sample_index);
        $display("Positive spikes: %0d", total_positive);
        $display("Negative spikes: %0d", total_negative);
        $display("Combined spikes: %0d",
                 total_positive + total_negative);
        $display("Neuron updates: %0d", 26*254);

        $fclose(trace_file);
        $finish;
    end

endmodule
