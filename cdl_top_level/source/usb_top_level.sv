`timescale 1ns / 10ps

module usb_top_level #(
    // parameters
) (
    input logic clk, 
    input logic n_rst,
    input logic hsel,
    input logic [3:0] haddr,
    input logic [1:0] htrans,
    input logic [1:0] hsize,
    input logic hwrite,
    input logic [31:0] hwdata,
    input logic dp_in,
    input logic dm_in,
    output logic D_mode,
    output logic [31:0] hrdata,
    output logic hresp,
    output logic hready,
    output logic dp_out,
    output logic dm_out
);

logic [3:0] rx_packet;
logic [3:0] tx_packet;
logic [6:0] buffer_occupancy;
logic [7:0] rx_data, rx_packet_data, tx_data, tx_packet_data;
logic rx_data_ready, rx_transfer_active, rx_error, flush, clear, get_rx_data, store_tx_data, store_rx_packet_data, get_tx_packet_data, tx_transfer_active, tx_error;

ahb_sub #() AHB(.*);
USB_RX RX(.*);
data_buffer db(.clk(clk), .n_rst(n_rst), .clear(clear), .flush(flush), .RX_data(rx_data), .get_RX_data(get_rx_data), .RX_packet_data(rx_packet_data), .store_RX_packet_data(store_rx_packet_data), .TX_data(tx_data), .store_TX_data(store_tx_data), .get_TX_packet_data(get_tx_packet_data), .TX_packet_data(tx_packet_data), .buffer_occupancy(buffer_occupancy));
USB_TX TX(.clk(clk), .n_rst(n_rst), .TX_packet(tx_packet), .TX_transfer_active(tx_transfer_active), .TX_error(tx_error), .get_TX_packet_data(get_tx_packet_data), .TX_packet_data(tx_packet_data), .buffer_occupancy(buffer_occupancy), .dp_out(dp_out), .dm_out(dm_out));


endmodule

