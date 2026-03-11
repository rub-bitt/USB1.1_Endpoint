`timescale 1ns / 10ps
/* verilator coverage_off */

module tb_TX_and_Buffer ();

    localparam CLK_PERIOD = 10ns;

    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars;
    end

    logic clk, n_rst;

    // clockgen
    always begin
        clk = 0;
        #(CLK_PERIOD / 2.0);
        clk = 1;
        #(CLK_PERIOD / 2.0);
    end

    task reset_dut;
    begin
        n_rst = 0;
        @(posedge clk);
        @(posedge clk);
        @(negedge clk);
        n_rst = 1;
        @(posedge clk);
        @(posedge clk);
    end
    endtask

    logic clear, flush, store_RX_packet_data, store_TX_data, get_RX_data, dp_out, dm_out, TX_transfer_active, TX_error;
    logic [7:0] TX_data, RX_packet_data, RX_data;
    logic [3:0] TX_packet;
    logic [6:0] buffer_occupancy;

    TX_and_Buffer #() DUT (.*);

    task write;
        input logic [6:0] num_bytes;
        input logic [63:0][7:0] test_data;
        input logic rx; //0 for TX, 1 for RX
    begin
        if(!rx) begin
            for(int i = 0; i < num_bytes; i++) begin
                @(negedge clk);
                store_TX_data = 1;
                TX_data = test_data[i];
            end
            @(negedge clk);
            store_TX_data = 0;
        end
        else if(rx) begin
            for(int i = 0; i < num_bytes; i++) begin
                @(negedge clk);
                store_RX_packet_data = 1;
                RX_packet_data = test_data[i];
            end
            @(negedge clk);
            store_RX_packet_data = 0;
        end
    end
    endtask

    // task read;
    //     input logic [6:0] num_bytes;
    //     input logic [63:0][7:0] test_data;
    //     input logic rx;
    //     input logic expected_err;
    // begin
        
    //     automatic logic [63:0][7:0] read_data = 0;;

        
    //     if(!rx) begin
    //         for(int i = 0; i < num_bytes; i++) begin
    //             @(negedge clk);
    //             get_TX_packet_data = 1;
    //             @(negedge clk);
    //             get_TX_packet_data = 0;
    //             read_data[i] = TX_packet_data;
    //         end
    //     end

    //     else if(rx) begin
    //         for(int i = 0; i < num_bytes; i++) begin
    //             @(negedge clk);
    //             get_RX_data = 1;
    //             @(negedge clk);
    //             get_RX_data = 0;
    //             read_data[i] = RX_data;
    //         end
    //     end
    //     // if(((read_data != test_data) || buffer_occupancy != 0) && (expected_err == 0))  begin
    //     //     $display("Test Failed");
    //     // end
    //     // else if((expected_err == 0)) begin
    //     //     $display("Test Passed");
    //     // end
    // end
    // endtask

    initial begin
        logic [63:0][7:0] test_data;
        string test_name;
        n_rst = 1;
        flush = 0;
        clear = 0;
        store_RX_packet_data = 0;
        store_TX_data = 0;
        get_RX_data = 0;
        RX_packet_data = 0;
        TX_data = 0;
        TX_packet = 0;

        reset_dut;
        
        for(int i = 0; i < 64; i++) begin
            test_data[i] = i + 1;
        end

        test_name = "ACK Packet";
        TX_packet = 2;
        #(100ns);
        TX_packet = 0;
        #(1500ns);
        TX_packet = 10;
        test_name = "NAK Packet";
        #(100ns);
        TX_packet = 0;
        #(1500ns);
        TX_packet = 14;
        test_name = "STALL Packet";
        #(100ns);
        TX_packet = 0;
        #(1500ns);
    
        write(.num_bytes(1), .test_data(test_data), .rx(0));
        TX_packet = 3;
        test_name = "1 byte DATA0 Packet";
        #(100ns)
        TX_packet = 0;
        #(2200ns);
        TX_packet = 11;
        write(.num_bytes(1), .test_data(test_data), .rx(0));
        test_name = "1 byte DATA1 Packet";
        #(100ns)
        TX_packet = 0;
        #(2500ns);

        write(.num_bytes(64), .test_data(test_data), .rx(0));
        TX_packet = 3;
        test_name = "64 byte DATA0 Packet";
        #(100ns);
        TX_packet = 0;
        #(45000ns);
        TX_packet = 11;
        write(.num_bytes(64), .test_data(test_data), .rx(0));
        test_name = "64 byte DATA1 Packet";
        #(100ns);
        TX_packet = 0;
        #(45000ns);

        TX_packet = 3;
        test_name = "DATA0 Packet with empty buffer";
        #(100ns);
        TX_packet = 0;
        #(1500ns);

        TX_packet = 11;
        test_name = "DATA1 Packet with empty buffer";
        #(100ns);
        TX_packet = 0;
        #(1500ns);
        
        
       

        $finish;
    end
endmodule

/* verilator coverage_on */

