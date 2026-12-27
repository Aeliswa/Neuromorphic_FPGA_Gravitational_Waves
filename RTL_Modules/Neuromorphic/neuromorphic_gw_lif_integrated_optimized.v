`timescale 1ns/1ps

module neuromorphic_gw_lif_integrated_optimized (
    input wire clk,
    input wire rst,
    input wire start,

    output wire [2031:0] prediction_bus,
    output wire [4:0] sample_idx,
    output wire sample_done,
    output wire done,

    output wire [126:0] positive_spike_bus,
    output wire [126:0] negative_spike_bus,

    output wire [2031:0] positive_membrane_bus,
    output wire [2031:0] negative_membrane_bus
);

    neuromorphic_gw_integrated ann_core (
        .clk(clk),
        .rst(rst),
        .start(start),
        .prediction_bus(prediction_bus),
        .sample_idx(sample_idx),
        .sample_done(sample_done),
        .done(done)
    );

    ann_lif_dual_channel_optimized lif_stage (
        .clk(clk),
        .rst(rst),
        .sample_valid(sample_done),
        .prediction_bus(prediction_bus),
        .positive_spike_bus(positive_spike_bus),
        .negative_spike_bus(negative_spike_bus),
        .positive_membrane_bus(positive_membrane_bus),
        .negative_membrane_bus(negative_membrane_bus)
    );

endmodule
