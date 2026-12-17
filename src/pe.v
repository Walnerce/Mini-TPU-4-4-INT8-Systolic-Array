`default_nettype none

module pe(
    input wire clk,
    input wire rst_n,
    input wire load_w,
    input wire signed [7:0] a_in, 
    input wire signed [15:0] p_in,    
    output reg signed [7:0] a_out,
    output reg signed [15:0] p_out,
    output wire signed [7:0] w_out
);

    reg signed [7:0] w_reg;
    assign w_out = w_reg;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            w_reg <= 8'b0;
            a_out <= 8'b0;
            p_out <= 16'b0;
        end else if (load_w) begin
            w_reg <= a_in;
            a_out <= w_reg;
        end else begin
            p_out <= p_in + (a_in * w_reg);
            a_out <= a_in;
        end
    end


endmodule