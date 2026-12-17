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

    // Instantiate the processing elements (PEs)
    wire signed [7:0] a_row0_out, a_row1_out;
    wire signed [15:0] p_col0_out, p_col1_out;
    reg signed [7:0] a_row1_skew;

    wire signed [7:0] a_row1_mux = load_w ? a_row1_in : a_row1_skew;
    wire signed [7:0] a_00_to_01, a_10_to_11;
    wire signed [15:0] w_00_to_01, w_10_to_11;
    wire signed [15:0] p_00_to_10, p_01_to_11;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            a_row1_skew <= 8'b0;
        end else begin
            a_row1_skew <= a_row1_in; 
        end
    end

    // Row 0, Col 0
    pe pe00 (
        .clk    (clk),
        .rst_n  (rst_n),
        .load_w (load_w),
        .a_in   (a_row0_in),
        .p_in   (16'sd0),
        .a_out  (a_00_to_01),
        .p_out  (p_00_to_10),
        .w_out  (w_00_to_01)
    );

    // Row 0, Col 1
    pe pe01 (
        .clk    (clk),
        .rst_n  (rst_n),
        .load_w (load_w),
        .a_in   (load_w ? w_00_to_01 : a_00_to_01),
        .p_in   (16'sd0),
        .a_out  (),
        .p_out  (p_01_to_11),
        .w_out  ()
    );

    // Row 1, Col 0
    pe pe10 (
        .clk    (clk),
        .rst_n  (rst_n),
        .load_w (load_w),
        .a_in   (a_row1_mux),
        .p_in   (p_00_to_10),
        .a_out  (a_10_to_11),
        .p_out  (c_col0_out),
        .w_out  (w_10_to_11)
    );

    // Row 1, Col 1
    pe pe11 (
        .clk    (clk),
        .rst_n  (rst_n),
        .load_w (load_w),
        .a_in   (load_w ? w_10_to_11 : a_10_to_11),
        .p_in   (p_01_to_11),
        .a_out  (),
        .p_out  (c_col1_out),
        .w_out  ()
    );


endmodule