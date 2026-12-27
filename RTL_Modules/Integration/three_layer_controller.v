
module three_layer_controller (
    input wire clk,
    input wire rst,
    input wire start,

    output reg [4:0] sample_idx,
    output reg layer1_start,
    output reg layer2_start,
    output reg layer3_start,

    output reg layer1_rst,
    output reg layer2_rst,
    output reg layer3_rst,

    input wire layer1_done,
    input wire layer2_done,
    input wire layer3_done,

    output reg done,
    output reg sample_done
);

    localparam IDLE       = 3'd0;
    localparam RESET_L    = 3'd1;
    localparam RUN_L1     = 3'd2;
    localparam RUN_L2     = 3'd3;
    localparam RUN_L3     = 3'd4;
    localparam NEXT_SAMPLE = 3'd5;
    localparam FINISHED   = 3'd6;

    reg [2:0] state;
    reg [1:0] reset_count;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE;
            sample_idx <= 0;
            layer1_start <= 0;
            layer2_start <= 0;
            layer3_start <= 0;
            layer1_rst <= 1;
            layer2_rst <= 1;
            layer3_rst <= 1;
            done <= 0;
            sample_done <= 0;
            reset_count <= 0;
        end
        else begin

            layer1_start <= 0;
            layer2_start <= 0;
            layer3_start <= 0;
            sample_done <= 0;

            layer1_rst <= 0;
            layer2_rst <= 0;
            layer3_rst <= 0;

            case (state)

                IDLE: begin
                    done <= 0;
                    if (start) begin
                        sample_idx <= 0;
                        layer1_rst <= 1;
                        layer2_rst <= 1;
                        layer3_rst <= 1;
                        reset_count <= 0;
                        state <= RESET_L;
                    end
                end

                RESET_L: begin
                    if (reset_count == 2) begin
                        reset_count <= 0;
                        layer1_start <= 1;
                        state <= RUN_L1;
                    end
                    else begin
                        reset_count <= reset_count + 1;
                        layer1_rst <= 1;
                        layer2_rst <= 1;
                        layer3_rst <= 1;
                    end
                end

                RUN_L1: begin
                    layer1_start <= 1;
                    if (layer1_done)
                        state <= RUN_L2;
                end

                RUN_L2: begin
                    layer2_start <= 1;
                    if (layer2_done)
                        state <= RUN_L3;
                end

                RUN_L3: begin
                    layer3_start <= 1;
                    if (layer3_done) begin
                        sample_done <= 1;
                        state <= NEXT_SAMPLE;
                    end
                end

                NEXT_SAMPLE: begin
                    if (sample_idx == 25) begin
                        done <= 1;
                        state <= FINISHED;
                    end
                    else begin
                        sample_idx <= sample_idx + 1;
                        reset_count <= 0;
                        state <= RESET_L;
                    end
                end

                FINISHED: begin
                    done <= 1;
                end

                default: state <= IDLE;

            endcase
        end
    end

endmodule
