from pathlib import Path

repo = Path("/content/Neuromorphic_FPGA_Gravitational_Waves")
rtl_dir = repo / "RTL_Modules"

code = r"""
module fixed_point_rounding (
    input wire signed [31:0] data_in,
    output reg signed [15:0] data_out
);

    reg signed [32:0] magnitude;
    reg signed [32:0] rounded_magnitude;
    reg signed [32:0] rounded;

    always @(*) begin
        if (data_in < 0)
            magnitude = -{data_in[31], data_in};
        else
            magnitude = {data_in[31], data_in};

        rounded_magnitude =
            (magnitude + 33'sd2048) >>> 12;

        if (data_in < 0)
            rounded = -rounded_magnitude;
        else
            rounded = rounded_magnitude;

        if (rounded > 33'sd32767)
            data_out = 16'sd32767;
        else if (rounded < -33'sd32768)
            data_out = -16'sd32768;
        else
            data_out = rounded[15:0];
    end

endmodule
"""

path = rtl_dir / "fixed_point_rounding.v"
path.write_text(code)

print("Rounding module created:", path.exists())
print("File size:", path.stat().st_size, "bytes")
