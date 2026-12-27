`timescale 1ns/1ps

module lif_neuron_optimized (
    input  wire                    clk,
    input  wire                    rst,
    input  wire                    enable,
    input  wire signed [15:0]       input_current,
    output reg                     spike,
    output reg signed [15:0]       membrane_potential
);

    // Q4.12 parameters
    localparam signed [15:0] LEAK_FACTOR = 16'sd3584; // 0.875
    localparam signed [15:0] THRESHOLD   = 16'sd4096; // 1.0

    wire signed [31:0] leak_product;
    wire signed [15:0] leaked_potential;
    wire signed [16:0] integrated_potential;

    // Q4.12 multiplication
    wire signed [18:0] scaled_potential;

    // Exact equivalent of (membrane_potential * 3584) >>> 12.
    // Since 3584/4096 = 7/8:
    // (8V - V) >>> 3 = (7V) >>> 3.
    assign scaled_potential =
        ({{3{membrane_potential[15]}}, membrane_potential} <<< 3)
        - {{3{membrane_potential[15]}}, membrane_potential};

    assign leaked_potential =
        scaled_potential >>> 3;

    assign integrated_potential =
        {leaked_potential[15], leaked_potential}
        + {input_current[15], input_current};

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            membrane_potential <= 16'sd0;
            spike <= 1'b0;
        end
        else begin
            spike <= 1'b0;

            if (enable) begin
                if ($signed(integrated_potential) >=
                    $signed({THRESHOLD[15], THRESHOLD})) begin

                    spike <= 1'b1;
                    membrane_potential <= 16'sd0;

                end
                else if (integrated_potential < -17'sd32768) begin
                    membrane_potential <= -16'sd32768;
                end
                else if (integrated_potential > 17'sd32767) begin
                    membrane_potential <= 16'sd32767;
                end
                else begin
                    membrane_potential <= integrated_potential[15:0];
                end
            end
        end
    end

endmodule
