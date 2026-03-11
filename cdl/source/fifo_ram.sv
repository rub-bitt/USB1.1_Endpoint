`timescale 1ns / 10ps

module fifo_ram #(
    // parameters
) (
    input logic clk, 
    input logic n_rst,
    input logic flush,
    input logic clear,
    input logic write_en,
    input logic read_en,
    input logic [6:0] write_ptr,
    input logic [6:0] read_ptr,
    input logic [7:0] write_data,
    input logic get_RX_data,
    input logic get_TX_packet_data,
    output logic [7:0] RX_data,
    output logic [7:0] TX_packet_data
    //output logic [7:0] read_data
);

logic [63:0][7:0] data, next_data;
//logic [7:0] next_read_data;
logic [7:0] next_RX_data, next_TX_packet_data;

always_ff @ (posedge clk, negedge n_rst) begin
    if(!n_rst) begin
        data <= 0;
        //read_data <= 0;
        RX_data <= 0;
        TX_packet_data <= 0;
    end
    else begin
        data <= next_data;
        //read_data <= next_read_data;
        RX_data <= next_RX_data;
        TX_packet_data <= next_TX_packet_data;
    end
end

always_comb begin
    next_data = data;
    //next_read_data = 0;
    next_RX_data = RX_data;
    next_TX_packet_data = TX_packet_data;
    if(flush || clear) begin
        next_data = 0;
    end
    else if(write_en) begin
        next_data[write_ptr] = write_data;
    end
    else if(read_en) begin
        next_data[read_ptr] = 0;
    end

    if(read_en && get_RX_data) begin
        next_RX_data = data[read_ptr];
    end
    else if(read_en && get_TX_packet_data) begin
        next_TX_packet_data = data[read_ptr];
    end
end 

endmodule

