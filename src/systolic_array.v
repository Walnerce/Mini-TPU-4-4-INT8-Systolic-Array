`default_nettype none

module systolic_array (
    input  wire               clk,
    input  wire               rst_n,
    input  wire               load_w,       // 1 = shift weights across rows, 0 = compute
    input  wire signed [7:0]  a_row0_in,    // Row 0 input stream (PE[0][0])
    input  wire signed [7:0]  a_row1_in,    // Row 1 input stream (PE[1][0] via skew reg)
    output wire signed [15:0] c_col0_out,   // Bottom partial sum from Column 0 (PE[1][0])
    output wire signed [15:0] c_col1_out    // Bottom partial sum from Column 1 (PE[1][1])
);

    

endmodule