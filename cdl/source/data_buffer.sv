`timescale 1ns / 10ps

module data_buffer #(
    // parameters
) (
    input logic clk, 
    input logic n_rst,
    input logic flush,
    input logic clear,
    input logic store_RX_packet_data,
    input logic store_TX_data,
    input logic get_RX_data,
    input logic get_TX_packet_data,
    input logic [7:0] RX_packet_data,
    input logic [7:0] TX_data,
    output logic [7:0] RX_data,
    output logic [7:0] TX_packet_data,
    output logic [6:0] buffer_occupancy
);

logic write_en, read_en;
logic [6:0] next_buffer_occupancy, write_ptr, read_ptr, next_write_ptr, next_read_ptr;
logic [7:0] write_data;
//logic [7:0] read_data next_RX_data, next_TX_packet_data;

//fifo_ram FIFO(.clk(clk), .n_rst(n_rst), .write_data(write_data), .read_data(read_data), .write_en(write_en), .read_en(read_en), .write_ptr(write_ptr), .read_ptr(read_ptr), .flush(flush), .clear(clear)); 
fifo_ram FIFO(.*);

always_ff @(posedge clk, negedge n_rst) begin
    if(!n_rst) begin
        write_ptr <= 0;
        read_ptr <= 0;
        buffer_occupancy <= 0;
    end
    else begin
        write_ptr <= next_write_ptr;
        read_ptr <= next_read_ptr;
        buffer_occupancy <= next_buffer_occupancy;
    end
end

always_comb begin
    write_en = 0;
    read_en = 0;
    next_write_ptr = write_ptr;
    next_read_ptr = read_ptr;
    write_data = 0;
    //RX_data = RX_data;
    //TX_packet_data = TX_packet_data;
    next_buffer_occupancy = buffer_occupancy;
    
    if((store_RX_packet_data || store_TX_data) && (buffer_occupancy != 64)) begin
        write_en = 1;
    end

    if((get_RX_data || get_TX_packet_data) && (buffer_occupancy != 0)) begin
        read_en = 1;
    end

    if(flush || clear) begin
        next_write_ptr = 0;
    end
    else if(write_en && (write_ptr != 63)) begin
        next_write_ptr = write_ptr + 1;
    end
    else if(write_en) begin
        next_write_ptr = 0;
    end

    if(flush || clear) begin
        next_read_ptr = 0;
    end
    else if(read_en && (read_ptr != 63)) begin
        next_read_ptr = read_ptr + 1;
    end
    else if(read_en) begin
        next_read_ptr = 0;
    end
    

    if(flush || clear) begin
        next_buffer_occupancy = 0;
    end
    else if(write_en) begin
        next_buffer_occupancy = buffer_occupancy + 1;
    end
    else if(read_en) begin
        next_buffer_occupancy = buffer_occupancy - 1;
    end
    

    if(store_RX_packet_data) begin
        write_data = RX_packet_data;
    end
    else if(store_TX_data) begin
        write_data = TX_data;
    end

    //if(get_RX_data) begin
     //   RX_data = read_data;
    //end
    //else if(get_TX_packet_data) begin
     //   TX_packet_data = read_data;
    //end
end

endmodule

