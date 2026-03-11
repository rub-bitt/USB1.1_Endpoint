`timescale 1ns / 10ps

module USB_RX(
    input logic clk, n_rst, dp_in, dm_in,
    input logic [6:0] buffer_occupancy,
    output logic rx_data_ready, rx_transfer_active,
    output logic rx_error, flush, store_rx_packet_data,
    output logic [3:0] rx_packet,
    output logic [7:0] rx_packet_data
);
    logic shift_enable, d_dec, stuff_bit, dp_sync, dm_sync, eop, clear;
    logic pid_set, pid_err;

    sync_high sh(.clk(clk), .n_rst(n_rst), .async_in(dp_in), .sync_out(dp_sync));

    sync_low sl(.clk(clk), .n_rst(n_rst), .async_in(dm_in), .sync_out(dm_sync));

    //bit_stuff_detector bs(.clk(clk), .n_rst(n_rst), .shift_enable(shift_enable),
    //.d_dec(d_dec), .stuff_bit(stuff_bit));

    eop_detector eod(.dp_sync(dp_sync), .dm_sync(dm_sync), .eop(eop));
    
    edge_detector edd(.clk(clk), .n_rst(n_rst), .dp_sync(dp_sync), .clear(clear));

    decoder dec(.clk(clk), .n_rst(n_rst), .shift_enable(shift_enable),
    .dp_sync(dp_sync), .eop(eop), .d_dec(d_dec));

    timer_cdl timer(.clk(clk), .n_rst(n_rst), .clear(clear), .stuff_bit(stuff_bit),
        .rx_transfer_active(rx_transfer_active), .rx_data_ready(rx_data_ready),
        .shift_enable(shift_enable));

    shift_register sr(.clk(clk), .n_rst(n_rst), .shift_enable(shift_enable),
        .stuff_bit(stuff_bit), .d_dec(d_dec), .rx_packet_data(rx_packet_data));

    rcu_cdl rcu(.clk(clk), .n_rst(n_rst), .shift_enable(shift_enable), .clear(clear),
        .rx_data_ready(rx_data_ready), .eop(eop), .pid_err(pid_err),
        .rx_packet_data(rx_packet_data), .buffer_occupancy(buffer_occupancy),
        .pid_set(pid_set), .rx_transfer_active(rx_transfer_active),
        .store_rx_packet_data(store_rx_packet_data), .flush(flush),
        .rx_error(rx_error));

    pid_detector pd(.clk(clk), .n_rst(n_rst), .flush(flush), .pid_set(pid_set),
        .rx_packet_data(rx_packet_data), .pid_err(pid_err), .rx_packet(rx_packet));


endmodule
