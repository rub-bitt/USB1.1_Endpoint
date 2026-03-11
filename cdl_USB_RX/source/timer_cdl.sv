`timescale 1ns / 10ps

module timer_cdl(
    input logic clk, n_rst, clear, stuff_bit, rx_transfer_active,
    output logic rx_data_ready, shift_enable
    // output logic [4:0] count_out, co2
);
    logic [4:0] count_out, co2;
    logic count_enable, cl;
    flex_counter #(.SIZE(5)) fc1(.clk(clk), .n_rst(n_rst & rx_transfer_active),
    .clear(), .count_enable(rx_transfer_active), .rollover_val(5'd8),
    .count_out(count_out), .rollover_flag(shift_enable));
    //always_comb begin
        //if(count_out == 5'd8 | count_out == 5'd16 | count_out == 5'd24)
        //    shift_enable = 1;
        //else
        //    shift_enable = 0;
    //end
    // assign count_enable = shift_enable & ~stuff_bit;
    flex_counter #(.SIZE(4)) fc2(.clk(clk), .n_rst(n_rst & rx_transfer_active),
    .clear(), .count_enable(shift_enable), .rollover_val(4'd8),
    .count_out(co2), .rollover_flag(rx_data_ready));



endmodule
