`timescale 1ns / 10ps

module data_clock #(
    // parameters
) (
    input logic clk, 
    input logic n_rst,
    output logic data_clk
);

logic [4:0] count_out;

flex_counter #(.SIZE(5)) count1(.clk(clk), .n_rst(n_rst), .clear(0), .count_enable(1'b1), .rollover_val(5'h19), .count_out(count_out));

always_comb begin
    data_clk = 0;
    if(count_out == 8 || count_out == 16 || count_out == 25) begin
        data_clk = 1;
    end
end





endmodule

