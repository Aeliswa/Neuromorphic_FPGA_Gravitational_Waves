
module third_layer_integrated (
    input wire clk,
    input wire rst,
    input wire start,
    input wire [511:0] input_bus,
    output reg done,
    output reg [2031:0] output_bus
);

    reg signed [15:0] weight_mem [0:4063];
    reg signed [15:0] bias_mem [0:126];

    reg [5:0] input_idx;
    reg [6:0] neuron_idx;

    wire signed [15:0] current_input;
    reg signed [31:0] accumulator;

    wire signed [31:0] product;
    wire signed [31:0] mac_sum;
    wire signed [31:0] bias_extended;
    wire signed [31:0] final_sum;
    wire signed [15:0] rounded_output;

    assign current_input =
        input_bus[input_idx * 16 +: 16];

    assign product =
        current_input *
        weight_mem[neuron_idx * 32 + input_idx];

    assign mac_sum = accumulator + product;

    assign bias_extended = {
        {4{bias_mem[neuron_idx][15]}},
        bias_mem[neuron_idx],
        12'b0
    };

    assign final_sum = mac_sum + bias_extended;

    fixed_point_rounding rounding_unit (
        .data_in(final_sum),
        .data_out(rounded_output)
    );

    initial begin
        $readmemh(
            "fixed_point_parameters/network_4_weight.mem",
            weight_mem
        );

        $readmemh(
            "fixed_point_parameters/network_4_bias.mem",
            bias_mem
        );
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            input_idx <= 0;
            neuron_idx <= 0;
            accumulator <= 0;
            done <= 0;
            output_bus <= 0;
        end
        else if (start && !done) begin
            accumulator <= mac_sum;

            if (input_idx == 31) begin
                output_bus[neuron_idx*16 +: 16]
                    <= rounded_output;

                accumulator <= 0;
                input_idx <= 0;

                if (neuron_idx == 126)
                    done <= 1;
                else
                    neuron_idx <= neuron_idx + 1;
            end
            else begin
                input_idx <= input_idx + 1;
            end
        end
    end

endmodule
