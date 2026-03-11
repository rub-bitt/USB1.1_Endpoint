`timescale 1ns / 10ps

module ahb_sub #(
    // parameters
    parameter OUT = 4'b0001,
    parameter IN = 4'b1001,
    parameter DATA0 = 4'b0011,
    parameter DATA1 = 4'b1011,
    parameter ACK = 4'b0010,
    parameter NAK = 4'b1010,
    parameter STALL = 4'b1110
) (
    input logic clk, n_rst,
    input logic hsel, hwrite,
    input logic [1:0]hsize,
    input logic [3:0]haddr,
    input logic [1:0]htrans,
    input logic [31:0]hwdata,

    input logic [3:0]rx_packet,
    input logic rx_transfer_active, rx_error, rx_data_ready,
    input logic [7:0]rx_data,
    input logic tx_transfer_active, tx_error,
    input logic [6:0]buffer_occupancy,

    output logic hready, hresp,
    output logic [31:0]hrdata,
    output logic [3:0]tx_packet,
    output logic clear, get_rx_data, store_tx_data,
    output logic [7:0]tx_data,
    output logic D_mode
);

    //declarations

    logic [7:0] mem[15:0]; //format -> [depth] mem [no of elements]
    logic [31:0]data_buffer, next_data_buffer;
    logic [7:0] tx_control, next_tx_control;
    logic valid_transfer; //error signal--triggers hresp
    logic [7:0] flush_reg, next_flush_reg;

    logic [3:0]writeSel, curr_writeSel;
    logic[1:0] curr_hsize;
    logic curr_hsel, curr_hwrite, curr_valid_transfer;
    logic [3:0]readSel;
    logic[1:0]curr_htrans;
    //logic hresp_read, hresp_write;

    logic [31:0]next_hrdata, popped_data, next_popped_data;
    //logic[7:0]curr_tx_data;

    typedef enum logic [4:0] {IDLE=1, SEND1=2, SEND2=3, SEND3=4, SEND4=5, ERR1=6, ERR2=7,
    READ1 = 8, READ2=9, READ3=10, READ4=11, WAIT1=12, GET1=13, GET2 = 14, GET3=15, GET4=16, WAIT2=17, WAIT3=18, WAIT4=19}State_t;

    State_t state, next_state;

    logic[7:0] rx_status;

    always_ff @(posedge clk, negedge n_rst ) begin : dataReg
        if(!n_rst) begin
            hrdata <= '0; 

            flush_reg <= '0;
            tx_control <= '0;
            data_buffer <= '0;
            //curr_tx_data <= '0;
        end
        else begin
            hrdata <= next_hrdata;

            flush_reg <= next_flush_reg;
            tx_control <= next_tx_control;
            data_buffer <= next_data_buffer;
            //curr_tx_data <= tx_data;
        end
    end

    always_ff @(posedge clk, negedge n_rst) begin : writeSelreg
        if (!n_rst) begin
            curr_hsize <= '0;
            curr_htrans <= '0;
            curr_writeSel <= 4'hf;
            curr_hwrite <= '0;
            curr_hsel <= 0;
            curr_valid_transfer <= 0;
        end
        else begin
            curr_writeSel <= writeSel;
            curr_htrans <= htrans;
            curr_hsize <= hsize;
            curr_hsel <= hsel;
            curr_hwrite <= hwrite;
            curr_valid_transfer <= valid_transfer;
        end
    end

    always_ff @(posedge clk, negedge n_rst ) begin : state_diagram
        if(!n_rst) begin
            state <= IDLE;
            popped_data <= '0;
        end
        else begin
            state <= next_state;
            popped_data <= next_popped_data;
        end
    end

        
    always_comb begin: statusComb
        case(rx_packet)
            DATA1: rx_status = {1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0, 1'b0, rx_data_ready};
            DATA0: rx_status = {1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0, rx_data_ready};
            ACK: rx_status = {1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, rx_data_ready};
            OUT: rx_status = {1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0, rx_data_ready};
            IN: rx_status = {1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, rx_data_ready};
            default : rx_status = {1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, rx_data_ready};

        endcase
    end

    always_comb begin : adddressedRegs
        mem[0] = data_buffer[7:0];
        mem[1] = data_buffer[15:8];
        mem[2] = data_buffer[23:16];
        mem[3] = data_buffer[31:24];
        //mem[3:0] = next_data_buffer;
        mem[4] = rx_status;
        mem[5] = {6'b0,  tx_transfer_active, rx_transfer_active};
        mem[6] = {7'b0, rx_error};
        mem[7] = {7'b0, tx_error};
        mem[8] = {1'b0, buffer_occupancy};
        mem[9] = '0;
        mem[10] = '0;
        mem[11] = '0;
        mem[12] = next_tx_control; //must be cleared after packet is sent
        mem[13] = next_flush_reg;
        mem[14] = '0;
        mem[15] = '0;
    end
    

    always_comb begin : AddressDecoder
        writeSel = 4'hf;
        readSel = '0; 
        D_mode = 0;
        if (hsel) begin //address phase
            if (hwrite) begin
                writeSel = haddr;
                D_mode = 1;
            end
            else begin
                readSel = haddr;
                D_mode = 0;
            end
        end 
    end

    
    always_comb begin : tx_packet_Mux
        tx_packet = '0;
        case(tx_control) 
            8'h1: tx_packet = DATA0;
            8'h2: tx_packet = DATA1;
            8'h3: tx_packet = ACK;
            8'h4: tx_packet = NAK;
            8'h5: tx_packet = STALL;
            default: tx_packet = '0;
        endcase

        
    end

    always_comb begin : OutputSignals
        clear = flush_reg[0];
    end

    

    always_comb begin : error_detection
        valid_transfer = 1;
        if(hsel && (htrans == 2'd2) && hwrite) begin
            if (((writeSel >= 4'h4) && (writeSel <= 4'h8)) || (writeSel >= 4'he)) begin
                valid_transfer = 0;
            end
        end
        else if (hsel && (htrans == 2'd2) && !hwrite) begin
            if((readSel == 4'h7) || ((readSel >= 4'h9) && (readSel <= 4'hb)) || (readSel >= 4'he)) begin
                valid_transfer = 0;
            end
        end
        // else if (tx_error || rx_error) begin
        //     valid_transfer = 0;
        // end
    end

    

    //only writing to regs 0xc-f
    always_comb begin : writePath
        next_tx_control = tx_control;
        //valid_transfer = 0; //error signal needs to be registered
        next_flush_reg = flush_reg; //should be cleared after asserting clear signal
        next_data_buffer = data_buffer;

        // if (tx_transfer_active) begin
        //     next_tx_control = '0;
        // end
        if (hsel && !hwrite && (readSel <= 4'h3)) begin
            next_data_buffer = next_popped_data;
        end

        if (curr_hsel && curr_hwrite && (curr_htrans == 2'd2)) begin
            case(curr_writeSel)
                4'h0: begin
                    next_data_buffer = data_buffer;
                    if (curr_hsize == 2'd0) begin //1byte
                        next_data_buffer[7:0] = hwdata[7:0];
                    end
                    else if (curr_hsize == 2'd1) begin //2byte
                        next_data_buffer[15:0] = hwdata[15:0];
                    end
                    else if (curr_hsize == 2'd2) begin //4byte
                        next_data_buffer = hwdata;
                    end
                end

                4'h1: begin
                    next_data_buffer = data_buffer;
                    if (curr_hsize == 2'd0) begin //1byte
                        next_data_buffer[15:8]  = hwdata[15:8];                    
                    end
                end

                4'h2: begin
                    next_data_buffer = data_buffer;
                    if (curr_hsize == 2'd0) begin //1byte
                        next_data_buffer[23:16] = hwdata[23:16];
                    end
                    else if (curr_hsize == 2'd1) begin //2byte
                        next_data_buffer[31:16] = hwdata[31:16];
                    end

                end
                
                4'h3: begin
                    next_data_buffer = data_buffer;
                    if (curr_hsize == 2'd0) begin //1byte
                        next_data_buffer[31:24]  = hwdata[31:24];                    
                    end
                end

                4'hc: begin
                    next_tx_control = hwdata[7:0]; 
                end
                4'hd: begin
                    next_flush_reg = hwdata[15:8];
                end
                default: begin
                    next_tx_control = tx_control;
                    next_flush_reg = '0;
                    next_data_buffer = data_buffer;
                end
            endcase
        end  
    end

    // typedef struct packed {
    //     logic hresp;
        
    //     logic store_tx_data;
    //     logic get_rx_data;

    // } Out;
    logic data_buff_write, data_buff_read;
    always_comb begin: transferSignals
        data_buff_read = 0;
        data_buff_write = 0;
        if (hwrite  && (writeSel <= 4'h3) && hsel && (htrans == 2'd2)) begin
            data_buff_write = 1;
        end
        if (!hwrite  && (readSel <= 4'h3) && (htrans == 2'd2) &&hsel) begin
            data_buff_read = 1;
        end

    end

    always_comb begin : NextStateComb
        tx_data = '0;
        next_state = state;
        store_tx_data = 0;
        get_rx_data = 0;
        hresp = 0;
        hready = 1;
        next_popped_data = popped_data;

        case (state)
            IDLE: begin
                hready = 1;
                hresp = 0;
                tx_data = '0;
                next_state = state;
                store_tx_data = 0;
                get_rx_data = 0;
                hresp = 0;
                hready = 1;
                next_popped_data = popped_data;
                if (!valid_transfer) begin
                    next_state = ERR1;
                end 
                else if (data_buff_write) begin
                    next_state = WAIT1;
                end
                else if (data_buff_read) begin
                    next_state = GET1;
                end
            end

            ERR1: begin
                hready = 0;
                hresp = 1;
                next_state = ERR2;
            end

            ERR2: begin
                hready = 1;
                hresp = 1;
                next_state = IDLE;
            end

            WAIT1: begin
                if (!valid_transfer) begin
                    next_state = ERR1;
                end
                hready = 0;
                next_state = SEND1;
            end

            SEND1: begin
                if (!valid_transfer) begin
                    next_state = ERR1;
                end
                store_tx_data = 1;
                tx_data = data_buffer[7:0]; 
                hready = 0;
                next_state = SEND2;
                // if(curr_hsize > 2'd0) begin
                //     next_state = SEND2;                       
                // end
                // else begin
                //     next_state = IDLE;
                // end 
            end

            WAIT2: begin
                if (!valid_transfer) begin
                    next_state = ERR1;
                end
                hready = 0;
                next_state = SEND2;
            end

            SEND2: begin
                if (!valid_transfer) begin
                    next_state = ERR1;
                end
                store_tx_data = 1;
                hready = 0;
                next_state = SEND3;

                tx_data = data_buffer[15:8];              
                // if(curr_hsize > 2'd1) begin
                //     next_state = SEND3;                       
                // end
                // else begin
                //     next_state = IDLE;
                // end
                
            end

            WAIT3: begin
                if (!valid_transfer) begin
                    next_state = ERR1;
                end
                hready = 0;
                next_state = SEND3;
            end

            SEND3: begin
                if (!valid_transfer) begin
                    next_state = ERR1;
                end
                store_tx_data = 1;
                hready = 0;
                next_state = SEND4;

                tx_data = data_buffer[23:16];  
                // if(curr_hsize > 2'd2) begin
                //     next_state = SEND3;                       
                // end
                // else begin
                //     next_state = IDLE;
                // end
            end

            WAIT4: begin
                if (!valid_transfer) begin
                    next_state = ERR1;
                end
                hready = 0;
                next_state = SEND4;
            end

            SEND4: begin
                if (!valid_transfer) begin
                    next_state = ERR1;
                end
                hready = 0;

                store_tx_data = 1;
                tx_data = data_buffer[31:24];              
                next_state = IDLE;
            end

            GET1: begin
                if (!valid_transfer) begin
                    next_state = ERR1;
                end
                get_rx_data = 1;
                hready = 0;
                next_state = READ1;
            end

            READ1: begin
                if (!valid_transfer) begin
                    next_state = ERR1;
                end
                next_popped_data[7:0] = rx_data;
                hready = 0;
                if (buffer_occupancy > 7'd1) begin
                    next_state = GET2;
                end
                else begin
                    next_state = IDLE;
                end
            end

            GET2: begin
                if (!valid_transfer) begin
                    next_state = ERR1;
                end
                get_rx_data = 1;
                hready = 0;
                next_state = READ2;
            end

            READ2: begin
                if (!valid_transfer) begin
                    next_state = ERR1;
                end
                next_popped_data[15:8] = rx_data;
                hready = 0;
                if (buffer_occupancy > 7'd2) begin
                    next_state = GET3;
                end
                else begin
                    next_state = IDLE;
                end
            end

            GET3: begin
                if (!valid_transfer) begin
                    next_state = ERR1;
                end
                get_rx_data = 1;
                hready = 0;
                next_state = READ3;
            end

            READ3: begin
                if (!valid_transfer) begin
                    next_state = ERR1;
                end
                next_popped_data[23:16] = rx_data;
                hready = 0;
                if (buffer_occupancy > 7'd3) begin
                    next_state = GET4;
                end
                else begin
                    next_state = IDLE;
                end
            end

            GET4: begin
                if (!valid_transfer) begin
                    next_state = ERR1;
                end
                get_rx_data = 1;
                hready = 0;
                next_state = READ4;
            end

            READ4: begin
                if (!valid_transfer) begin
                    next_state = ERR1;
                end
                next_popped_data[31:24] = rx_data;
                hready = 0;
                next_state = IDLE;
            end

            default: begin 
                next_state = IDLE;
                store_tx_data = 0;
                hresp = 0;
                hready = 1;
            end
        endcase
    end


    always_comb begin : readPath
        next_hrdata = hrdata;

        if (hsel && !hwrite) begin
            case(readSel) 
                4'h0, 4'h1, 4'h2, 4'h3: begin
                    next_hrdata = next_popped_data;
                    // if (hsize == 2'd0) begin
                    //     next_hrdata = {24'b0, next_popped_data[7:0]};
                    // end
                    // else if (hsize == 2'd1) begin //2 byte read
                    //     next_hrdata = {16'b0, next_popped_data[15:0]};
                    // end
                    // else begin //4byte read
                    //     next_hrdata = next_popped_data;
                    // end
                end
               
                
                4'h8, 4'hc: begin
                    if (hsize == 2'd0) begin
                        next_hrdata = {24'b0, mem[readSel]};
                    end
                    else if (hsize == 2'd1) begin
                        next_hrdata = {16'b0, mem[readSel + 4'h1], mem[readSel]};
                    end
                    else if (hsize == 2'd2) begin //4 byte
                        next_hrdata = {mem[readSel + 4'h3], mem[(readSel + 4'h2)], mem[readSel + 4'h1], mem[readSel]};
                    end
                    else begin //8byte
                        next_hrdata = {mem[readSel + 4'h3], mem[(readSel + 4'h2)], mem[readSel + 4'h1], mem[readSel]};
                    end
                end
                4'h5, 4'hd: begin
                    if (hsize == 2'd0) begin
                        next_hrdata = {16'b0, mem[readSel], 8'b0};
                    end
                end
                
                4'h7: begin
                    if((hsize == 2'd0)) begin
                        next_hrdata =  {24'b0, mem[readSel]};
                    end
                end

                4'h4, 4'h6: begin
                    if (hsize == 2'd0) begin
                        next_hrdata = {24'b0, mem[readSel]};
                    end
                    else if (hsize == 2'd1) begin
                        next_hrdata = {16'b0, mem[readSel + 4'h1], mem[readSel]};
                    end
                    else if (hsize == 2'd2) begin //4 byte
                        next_hrdata = {mem[readSel + 4'h3], mem[(readSel + 4'h2)], mem[readSel + 4'h1], mem[readSel]};
                    end
                end

                
                default: begin
                    next_hrdata = hrdata;
                end
               
            endcase
        end        
    end



  

endmodule






