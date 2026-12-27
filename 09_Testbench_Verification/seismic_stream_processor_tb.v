

module seismic_stream_processor_tb;

    reg clk, rst, valid_in;
    reg signed [15:0] sensor_1, sensor_2, sensor_3, sensor_4;
    wire signed [17:0] sensor_average;
    wire valid_out;

    integer errors = 0;

    seismic_stream_processor dut (
        .clk(clk), .rst(rst), .valid_in(valid_in),
        .sensor_1(sensor_1), .sensor_2(sensor_2),
        .sensor_3(sensor_3), .sensor_4(sensor_4),
        .sensor_average(sensor_average), .valid_out(valid_out)
    );

    always #5 clk = ~clk;

    task check_result;
        input integer expected;
        begin
            @(posedge clk);
            #1;
            if (valid_out && sensor_average == expected)
                $display("PASS: Expected %0d, got %0d",
                         expected, sensor_average);
            else begin
                $display("FAIL: Expected %0d, got %0d",
                         expected, sensor_average);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        clk = 0;
        rst = 1;
        valid_in = 0;
        sensor_1 = 0;
        sensor_2 = 0;
        sensor_3 = 0;
        sensor_4 = 0;

        repeat (2) @(posedge clk);
        #1 rst = 0;

        // Test 1: Maximum positive values
        @(negedge clk);
        valid_in = 1;
        sensor_1 = 32767;
        sensor_2 = 32767;
        sensor_3 = 32767;
        sensor_4 = 32767;
        check_result(32767);

        // Test 2: Maximum negative values
        @(negedge clk);
        sensor_1 = -32768;
        sensor_2 = -32768;
        sensor_3 = -32768;
        sensor_4 = -32768;
        check_result(-32768);

        $display("------------------------------");

        if (errors == 0)
            $display("ALL EXTREME-VALUE TESTS PASSED");
        else
            $display("EXTREME-VALUE TESTS FAILED: %0d", errors);

        $finish;
    end

endmodule
