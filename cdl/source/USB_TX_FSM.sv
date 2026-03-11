`timescale 1ns / 10ps

module USB_TX_FSM #(
    // parameters
) (
    input logic clk, 
    input logic n_rst,
    input logic data_clk,
    input logic [6:0] buffer_occupancy,
    input logic [7:0] TX_packet_data,
    input logic [7:0] pid_byte,
    input logic [3:0] TX_packet,
    output logic TX_error,
    output logic TX_transfer_active,
    output logic get_TX_packet_data,
    output logic next_bit,
    output logic idle,
    output logic eop
);

typedef enum logic [5:0] {IDLE, SYNC1, SYNC2, SYNC3, SYNC4, SYNC5, SYNC6, SYNC7, SYNC8, PID1, PID2, 
PID3, PID4, PID5, PID6, PID7, PID8_DATA, PID8_WAIT, PID8_NODATA, DATA1, DATA2, DATA3, DATA4, DATA5, DATA6, DATA7,
DATA8_MORE, DATA8_MORE_WAIT, DATA8_DONE, EOP1, EOP2, ERROR} state;

state current_state, next_state;

always_comb begin : NextState
    next_state = current_state;
    case(current_state) 
        IDLE: begin
            if((TX_packet != 0) && data_clk) begin
                next_state = SYNC1;
            end
        end
        SYNC1: begin
            if(data_clk) begin
                next_state = SYNC2;
            end
        end
        SYNC2: begin
            if(data_clk) begin
                next_state = SYNC3;
            end
        end
        SYNC3: begin
            if(data_clk) begin
                next_state = SYNC4;
            end
        end
        SYNC4: begin
            if(data_clk) begin
                next_state = SYNC5;
            end
        end
        SYNC5: begin
            if(data_clk) begin
                next_state = SYNC6;
            end
        end
        SYNC6: begin
            if(data_clk) begin
                next_state = SYNC7;
            end
        end
        SYNC7: begin
            if(data_clk) begin
                next_state = SYNC8;
            end
        end
        SYNC8: begin
            if(data_clk) begin
                next_state = PID1;
            end
        end
        PID1: begin
            if(data_clk) begin
                next_state = PID2;
            end
        end
        PID2: begin
            if(data_clk) begin
                next_state = PID3;
            end
        end
        PID3: begin
            if(data_clk) begin
                next_state = PID4;
            end
        end
        PID4: begin
            if(data_clk) begin
                next_state = PID5;
            end
        end
        PID5: begin
            if(data_clk) begin
                next_state = PID6;
            end
        end
        PID6: begin
            if(data_clk) begin
                next_state = PID7;
            end
        end
        PID7: begin
           if(((pid_byte == 8'b11000011) || (pid_byte == 8'b11010100)) && data_clk) begin
                next_state = PID8_DATA;
           end
           else if(data_clk) begin
                next_state = PID8_NODATA;
           end
        end
        PID8_DATA: begin
            if(buffer_occupancy == 0) begin
                next_state = ERROR;
            end
            else begin
                next_state = PID8_WAIT;
            end
        end
        PID8_WAIT: begin
            if(data_clk) begin
                next_state = DATA1;
            end
        end
        PID8_NODATA: begin
            if(data_clk) begin
                next_state = EOP1;
            end
        end
        DATA1: begin
            if(data_clk) begin
                next_state = DATA2;
            end
        end
        DATA2: begin
            if(data_clk) begin
                next_state = DATA3;
            end
        end
        DATA3: begin
            if(data_clk) begin
                next_state = DATA4;
            end
        end
        DATA4: begin
            if(data_clk) begin
                next_state = DATA5;
            end
        end
        DATA5: begin
            if(data_clk) begin
                next_state = DATA6;
            end
        end
        DATA6: begin
            if(data_clk) begin
                next_state = DATA7;
            end
        end
        DATA7: begin
           if((buffer_occupancy != 0) && data_clk) begin
                next_state = DATA8_MORE;
           end
           else if(data_clk) begin
                next_state = DATA8_DONE;
           end
        end
        DATA8_MORE: begin
            next_state = DATA8_MORE_WAIT;
        end
        DATA8_MORE_WAIT: begin
            if(data_clk) begin
                next_state = DATA1;
            end
        end
        DATA8_DONE: begin
            if(data_clk) begin
                next_state = EOP1;
            end
        end
        EOP1: begin
            if(data_clk) begin
                next_state = EOP2;
            end
        end
        EOP2: begin
            if(data_clk) begin
                next_state = IDLE;
            end
        end
        ERROR: begin
            if(data_clk && (TX_packet != 0)) begin
                next_state = SYNC1;
            end
        end
    endcase
end

always_ff @ (posedge clk, negedge n_rst) begin
    if(!n_rst) begin
        current_state <= IDLE;
    end
    else begin
        current_state <= next_state;
    end
end

always_comb begin : OutputLogic
    TX_transfer_active = 0;
    idle = 0;
    eop = 0;
    next_bit = 0;
    get_TX_packet_data = 0;
    TX_error = 0;
    case(current_state) 
        IDLE: begin
            idle = 1;
        end
        SYNC1: begin
            TX_transfer_active = 1;
            TX_error = 0;
        end
        SYNC2: begin
            TX_transfer_active = 1;
        end
        SYNC3: begin
            TX_transfer_active = 1;
        end
        SYNC4: begin
            TX_transfer_active = 1;
        end
        SYNC5: begin
            TX_transfer_active = 1;
        end
        SYNC6: begin
            TX_transfer_active = 1;
        end
        SYNC7: begin
            TX_transfer_active = 1;
        end
        SYNC8: begin
            next_bit = 1;
            TX_transfer_active = 1;
        end
        PID1: begin
            next_bit = pid_byte[7];
            TX_transfer_active = 1;
        end
        PID2: begin
            next_bit = pid_byte[6];
            TX_transfer_active = 1;
        end
        PID3: begin
            next_bit = pid_byte[5];
            TX_transfer_active = 1;
        end
        PID4: begin
            next_bit = pid_byte[4];
            TX_transfer_active = 1;
        end
        PID5: begin
            next_bit = pid_byte[3];
            TX_transfer_active = 1;
        end
        PID6: begin
            next_bit = pid_byte[2];
            TX_transfer_active = 1;
        end
        PID7: begin
            next_bit = pid_byte[1];
            TX_transfer_active = 1;
        end
        PID8_NODATA: begin
            next_bit = pid_byte[0];
            TX_transfer_active = 1;
        end
        PID8_DATA: begin
            next_bit = pid_byte[0];
            TX_transfer_active = 1;
            get_TX_packet_data = 1;
        end
        PID8_WAIT: begin
            next_bit = pid_byte[0];
            TX_transfer_active = 1;
        end
        DATA1: begin
            next_bit = TX_packet_data[0];
            TX_transfer_active = 1;
        end
        DATA2: begin
            next_bit = TX_packet_data[1];
            TX_transfer_active = 1;
        end
        DATA3: begin
            next_bit = TX_packet_data[2];
            TX_transfer_active = 1;
        end
        DATA4: begin
            next_bit = TX_packet_data[3];
            TX_transfer_active = 1;
        end
        DATA5: begin
            next_bit = TX_packet_data[4];
            TX_transfer_active = 1;
        end
        DATA6: begin
            next_bit = TX_packet_data[5];
            TX_transfer_active = 1;
        end
        DATA7: begin
            next_bit = TX_packet_data[6];
            TX_transfer_active = 1;
        end
        DATA8_MORE: begin
            get_TX_packet_data = 1;
            next_bit = TX_packet_data[7];
            TX_transfer_active = 1;
        end
        DATA8_MORE_WAIT: begin
            next_bit = TX_packet_data[7];
            TX_transfer_active = 1;
        end
        DATA8_DONE: begin
            next_bit = TX_packet_data[7];
            TX_transfer_active = 1;
        end
        EOP1: begin
            eop = 1;
            TX_transfer_active = 1;
        end
        EOP2: begin
            eop = 1;
            TX_transfer_active = 1;
        end
        ERROR: begin
            TX_error = 1;
            TX_transfer_active = 0;
            idle = 1;
        end
    endcase
end



endmodule

