`timescale 1ns / 10ps

module shift_register(
    input logic clk, n_rst, shift_enable, stuff_bit, d_dec,
    output logic [7:0] rx_packet_data
);
    /*logic enter;
    always_comb begin
        if(d_dec == 1 & stuff_bit == 0)
            enter = 1;
        else
            enter = 0;
    end*/
    flex_sr #(.SIZE(8), .MSB_FIRST(0)) sr(.clk(clk), .n_rst(n_rst),
    .shift_enable(shift_enable), .load_enable(), .serial_in(d_dec),
    .parallel_in(), .serial_out(), .parallel_out(rx_packet_data));

endmodule
