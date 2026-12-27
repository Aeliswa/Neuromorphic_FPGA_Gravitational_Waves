
module neuromorphic_gw_integrated (
    input wire clk,
    input wire rst,
    input wire start,

    output wire [2031:0] prediction_bus,
    output wire [4:0] sample_idx,
    output wire sample_done,
    output wire done
);

    wire layer1_start;
    wire layer2_start;
    wire layer3_start;

    wire layer1_rst;
    wire layer2_rst;
    wire layer3_rst;

    wire layer1_done;
    wire layer2_done;
    wire layer3_done;

    wire [1023:0] layer1_output;
    wire [511:0] layer2_output;

    three_layer_controller controller (
        .clk(clk),
        .rst(rst),
        .start(start),

        .sample_idx(sample_idx),

        .layer1_start(layer1_start),
        .layer2_start(layer2_start),
        .layer3_start(layer3_start),

        .layer1_rst(layer1_rst),
        .layer2_rst(layer2_rst),
        .layer3_rst(layer3_rst),

        .layer1_done(layer1_done),
        .layer2_done(layer2_done),
        .layer3_done(layer3_done),

        .sample_done(sample_done),
        .done(done)
    );

    first_layer_integrated layer1 (
        .clk(clk),
        .rst(layer1_rst),
        .start(layer1_start),
        .sample_idx(sample_idx),
        .done(layer1_done),
        .output_bus(layer1_output)
    );

    second_layer_integrated layer2 (
        .clk(clk),
        .rst(layer2_rst),
        .start(layer2_start),
        .input_bus(layer1_output),
        .done(layer2_done),
        .output_bus(layer2_output)
    );

    third_layer_integrated layer3 (
        .clk(clk),
        .rst(layer3_rst),
        .start(layer3_start),
        .input_bus(layer2_output),
        .done(layer3_done),
        .output_bus(prediction_bus)
    );

endmodule
