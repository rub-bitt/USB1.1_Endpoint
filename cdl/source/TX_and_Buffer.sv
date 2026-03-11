`timescale 1ns / 10ps

module TX_and_Buffer #(
    // parameters
) (
    input logic clk, 
    input logic n_rst,
    input logic clear,
    input logic flush,
    input logic store_RX_packet_data,
    input logic [7:0] RX_packet_data,
    input logic get_RX_data,
    input logic store_TX_data,
    input logic [7:0] TX_data,
    input logic [3:0] TX_packet,
    output logic dp_out,
    output logic dm_out,
    output logic [6:0] buffer_occupancy,
    output logic TX_transfer_active,
    output logic TX_error,
    output logic [7:0] RX_data
);

logic get_TX_packet_data;
logic [7:0] TX_packet_data;

//data_clock dc(.*);
data_buffer db(.*);
USB_TX TX(.*);



endmodule

