`timescale 1ns / 10ps

module rcu_cdl(
    input logic clk, n_rst, shift_enable, clear, rx_data_ready, eop, pid_err,
    input logic [7:0] rx_packet_data,
    input logic [6:0] buffer_occupancy,
    output logic pid_set, rx_transfer_active, store_rx_packet_data,
    output logic flush, rx_error
);
    typedef enum bit[3:0] {IDLE, SYN, PID_WAIT, PID_RCV, PID_WRITE, PID_CHECK, RCV,
        WRITE, WAIT, EOP, ERR, EEOP, EIDLE} stateType;
    stateType state, next_state;
    logic [4:0] out;
    assign rx_transfer_active = out[4];
    assign store_rx_packet_data = out[3];
    assign rx_error = out[2];
    assign flush = out[1];
    assign pid_set = out[0];
    localparam sync = 8'b10000000;

    always_ff @(posedge clk, negedge n_rst) begin
        if(n_rst == 0)
            state <= IDLE;
        else
            state <= next_state;
    end

    always_comb begin
        next_state = state;
        out = 5'b0;
        case(state)
            IDLE: begin
                if(clear)
                    next_state = SYN;
                out = 5'b0;
            end
            SYN: begin
                if((rx_packet_data == sync) && rx_data_ready)
                    next_state = PID_WAIT;
                else if((rx_packet_data != sync) && rx_data_ready)
                    next_state = ERR;
                out = 5'b10010;
            end
            PID_WAIT: begin
                if(shift_enable && !eop)
                    next_state = PID_RCV;
                else if(shift_enable & eop)
                    next_state = ERR;
                out = 5'b10000;
            end
            PID_RCV: begin
                if(rx_data_ready)
                    next_state = PID_WRITE;
                else if(shift_enable & eop)
                    next_state = EEOP;
                out = 5'b10000;
            end
            PID_WRITE: begin
                next_state = PID_CHECK;
                out = 5'b10001;
            end
            PID_CHECK: begin
                if(pid_err)
                    next_state = ERR;
                else
                    next_state = RCV;
                out = 5'b10000;
            end
            RCV: begin
                if((buffer_occupancy == 0) && rx_data_ready)
                    next_state = WRITE;
                else if(shift_enable & eop)
                    next_state = EEOP;
                out = 5'b10000;
            end
            WRITE: begin
                if(eop)
                    next_state = WAIT;
                out = 5'b11000;
            end
            WAIT: begin
                if(eop)
                    next_state = EOP;
                else
                    next_state = ERR;
                out = 5'b10000;
            end
            EOP: begin
                if(clear)
                    next_state = IDLE;
                out = 5'b10000;
            end
            ERR: begin
                if(shift_enable && eop)
                    next_state = EEOP;
                out = 5'b10110;
            end
            EEOP: begin
                if(clear)
                    next_state = EIDLE;
                out = 5'b10100;
            end
            EIDLE: begin
                if(clear)
                    next_state = SYN;
                out = 5'b00100;
            end
        endcase
    end


endmodule
