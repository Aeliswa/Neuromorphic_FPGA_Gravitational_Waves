`timescale 1ns/1ps

module ann_lif_dual_channel_optimized (
    input wire clk,
    input wire rst,
    input wire sample_valid,

    input wire [2031:0] prediction_bus,

    output wire [126:0] positive_spike_bus,
    output wire [126:0] negative_spike_bus,

    output wire [2031:0] positive_membrane_bus,
    output wire [2031:0] negative_membrane_bus
);

    genvar i;

    generate
        for (i = 0; i < 127; i = i + 1) begin : LIF_CHANNELS

            wire signed [15:0] prediction;
            wire signed [15:0] positive_current;
            wire signed [15:0] negative_current;

            assign prediction = prediction_bus[i*16 +: 16];

            assign positive_current =
                prediction[15] ? 16'sd0 : prediction;

            assign negative_current =
                prediction[15] ? -prediction : 16'sd0;

            lif_neuron_optimized positive_lif (
                .clk(clk),
                .rst(rst),
                .enable(sample_valid),
                .input_current(positive_current),
                .spike(positive_spike_bus[i]),
                .membrane_potential(
                    positive_membrane_bus[i*16 +: 16]
                )
            );

            lif_neuron_optimized negative_lif (
                .clk(clk),
                .rst(rst),
                .enable(sample_valid),
                .input_current(negative_current),
                .spike(negative_spike_bus[i]),
                .membrane_potential(
                    negative_membrane_bus[i*16 +: 16]
                )
            );

        end
    endgenerate

endmodule
