
module seismic_stream_processor (
    input wire clk,
    input wire rst,
    input wire valid_in,

    input wire signed [15:0] sensor_1,
    input wire signed [15:0] sensor_2,
    input wire signed [15:0] sensor_3,
    input wire signed [15:0] sensor_4,

    output reg signed [17:0] sensor_average,
    output reg valid_out
);

    wire signed [17:0] sensor_sum;

    assign sensor_sum =
        {{2{sensor_1[15]}}, sensor_1} +
        {{2{sensor_2[15]}}, sensor_2} +
        {{2{sensor_3[15]}}, sensor_3} +
        {{2{sensor_4[15]}}, sensor_4};

    always @(posedge clk) begin
        if (rst) begin
            sensor_average <= 18'sd0;
            valid_out <= 1'b0;
        end
        else begin
            valid_out <= valid_in;

            if (valid_in)
                sensor_average <= sensor_sum >>> 2;
        end
    end

endmodule
