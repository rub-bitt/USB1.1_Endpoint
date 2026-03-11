`timescale 1ns / 10ps

module USB_TX #(
    // parameters
) (
    input logic clk, 
    input logic n_rst,
    //input logic data_clk,
    input logic [3:0] TX_packet,
    input logic [6:0] buffer_occupancy,
    input logic [7:0] TX_packet_data,
    output logic get_TX_packet_data,
    output logic TX_transfer_active,
    output logic TX_error,
    output logic dp_out,
    output logic dm_out
);

logic [7:0] pid_byte, next_pid_byte;
logic next_bit, idle, eop, dpout, dmout, data_clk;

always_comb begin
    next_pid_byte = pid_byte;
    if(TX_packet == 3) begin
        next_pid_byte = 8'b11000011;
    end
    if(TX_packet == 11) begin
        next_pid_byte = 8'b11010100;
    end
    if(TX_packet == 2) begin
        next_pid_byte = 8'b01001011;
    end
    if(TX_packet == 10) begin
        next_pid_byte = 8'b01011010;
    end
    if(TX_packet == 14) begin
        next_pid_byte = 8'b01111000;
    end
end

always_ff @ (posedge clk, negedge n_rst) begin
    if(!n_rst) begin
        pid_byte <= 0;
    end
    else begin
        pid_byte <= next_pid_byte;
    end
end


data_clock dc(.*);
USB_TX_FSM fsm(.*);
USB_TX_NRZI NRZI(.clk(data_clk), .*);




endmodule

