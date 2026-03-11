`timescale 1ns / 10ps

module bit_stuff_detector(
    input logic clk, n_rst, shift_enable, d_dec,
    output logic stuff_bit
);
    logic clear;
    assign clear = ~d_dec & shift_enable;
    flex_counter #(.SIZE(3)) fc(.clk(clk), .n_rst(n_rst), .clear(clear),
    .count_enable(shift_enable), .rollover_val(3'd6),
    .count_out(), .rollover_flag(stuff_bit));



endmodule
