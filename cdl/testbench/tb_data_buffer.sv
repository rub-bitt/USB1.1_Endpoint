`timescale 1ns / 10ps
/* verilator coverage_off */

module tb_data_buffer ();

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

    logic flush, clear, store_RX_packet_data, store_TX_data, get_RX_data, get_TX_packet_data;
    logic [7:0] RX_data, RX_packet_data, TX_data, TX_packet_data;
    logic [6:0] buffer_occupancy;
    logic [63:0][7:0] test_data;
    //string test_name;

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

    task read;
        input logic [6:0] num_bytes;
        input logic [63:0][7:0] test_data;
        input logic rx;
        input logic expected_err;
    begin
        
        automatic logic [63:0][7:0] read_data = 0;;

        
        if(!rx) begin
            for(int i = 0; i < num_bytes; i++) begin
                @(negedge clk);
                get_TX_packet_data = 1;
                @(negedge clk);
                get_TX_packet_data = 0;
                read_data[i] = TX_packet_data;
            end
        end

        else if(rx) begin
            for(int i = 0; i < num_bytes; i++) begin
                @(negedge clk);
                get_RX_data = 1;
                @(negedge clk);
                get_RX_data = 0;
                read_data[i] = RX_data;
            end
        end
        if(((read_data != test_data) || buffer_occupancy != 0) && (expected_err == 0))  begin
            $display("Test Failed");
        end
        else if((expected_err == 0)) begin
            $display("Test Passed");
        end
    end
    endtask


    
    data_buffer #() DUT (.*);


    initial begin
        string test_name;
        test_name = "";
        n_rst = 1;
        flush = 0;
        clear = 0;
        store_RX_packet_data = 0;
        store_TX_data = 0;
        get_RX_data = 0;
        get_TX_packet_data = 0;
        TX_data = 0;
        RX_packet_data = 0;
        
        
        reset_dut;
        // test_data = 0;
        // test_data[0] = 8'h11;
        // test_data[7] = 8'h22;
        // test_data[62] = 8'hff;

        for(int i = 0; i < 64; i++) begin
            test_data[i] = i + 1;
        end

        test_name = "1 byte write TX test";
        $display(test_name);
        write(.num_bytes(1), .test_data(test_data), .rx(0));
        if(buffer_occupancy != 1) begin
            $display("Test Failed");
        end
        else begin
            $display("Test Passed");
        end
        test_name = "1 byte read TX test";
        $display(test_name);
        read(.num_bytes(1), .test_data({63'b0,test_data[0]}), .rx(0), .expected_err(0));

        test_name = "32 byte write TX test";
        $display(test_name);
        write(.num_bytes(32), .test_data(test_data), .rx(0));
        if(buffer_occupancy != 32) begin
            $display("Test Failed");
        end
        else begin
            $display("Test Passed");
        end
        test_name = "32 byte read TX test";
        $display(test_name);
        read(.num_bytes(32), .test_data({32'b0,test_data[31:0]}), .rx(0), .expected_err(0));

        test_name = "64 byte write TX test";
        $display(test_name);
        write(.num_bytes(64), .test_data(test_data), .rx(0));
        if(buffer_occupancy != 64) begin
            $display("Test Failed");
        end
        else begin
            $display("Test Passed");
        end
        test_name = "64 byte read TX test";
        $display(test_name);
        read(.num_bytes(64), .test_data(test_data), .rx(0), .expected_err(0));

        test_name = "1 byte write RX test";
        $display(test_name);
        write(.num_bytes(1), .test_data(test_data), .rx(1));
        if(buffer_occupancy != 1) begin
            $display("Test Failed");
        end
        else begin
            $display("Test Passed");
        end
        test_name = "1 byte read RX test";
        $display(test_name);
        read(.num_bytes(1), .test_data({63'b0,test_data[0]}), .rx(1), .expected_err(0));

        test_name = "32 byte write RX test";
        $display(test_name);
        write(.num_bytes(32), .test_data(test_data), .rx(1));
        if(buffer_occupancy != 32) begin
            $display("Test Failed");
        end
        else begin
            $display("Test Passed");
        end
        test_name = "32 byte read RX test";
        $display(test_name);
        read(.num_bytes(32), .test_data({32'b0,test_data[31:0]}), .rx(1), .expected_err(0));

        test_name = "64 byte write RX test";
        $display(test_name);
        write(.num_bytes(64), .test_data(test_data), .rx(1));
        if(buffer_occupancy != 64) begin
            $display("Test Failed");
        end
        else begin
            $display("Test Passed");
        end
        test_name = "64 byte read RX test";
        $display(test_name);
        read(.num_bytes(64), .test_data(test_data), .rx(1), .expected_err(0));

        
        test_name = "Illegal pop test";
        $display(test_name);
        read(.num_bytes(64), .test_data(test_data), .rx(0), .expected_err(1));
        if(buffer_occupancy != 0) begin
            $display("Test Failed");
        end
        else begin
            $display("Test Passed");
        end

        test_name = "Illegal push test";
        $display(test_name);
        write(.num_bytes(65), .test_data(test_data), .rx(0));
        if(buffer_occupancy != 64) begin
            $display("Test Failed");
        end
        else begin
            $display("Test Passed");
        end

        @(negedge clk);
        test_name = "Flush test";
        $display(test_name);
        flush = 1;
        @(negedge clk);
        flush = 0;
        if(buffer_occupancy != 0) begin
            $display("Test Failed");
        end
        else begin
            $display("Test Passed");
        end
        
        @(negedge clk);
        test_name = "Clear test";
        write(.num_bytes(64), .test_data(test_data), .rx(0));
        @(negedge clk);
        test_name = "Clear test";
        $display(test_name);
        clear = 1;
        @(negedge clk);
        if(buffer_occupancy != 0) begin
            $display("Test Failed");
        end
        else begin
            $display("Test Passed");
        end

        



        // @(negedge clk);
        // TX_data = 8'b00000001;
        // store_TX_data = 1;
        // @(negedge clk);
        // TX_data = 2;
        // @(negedge clk);
        // TX_data = 3;
        // @(negedge clk);
        // TX_data = 4;
        // @(negedge clk);
        // TX_data = 5;
        // @(negedge clk);
        // store_TX_data = 0;
        // get_TX_packet_data = 1;
        // @(negedge clk);
        // @(negedge clk);
        // @(negedge clk);
        // @(negedge clk);
        // @(negedge clk);
        // get_TX_packet_data = 0;

        // @(negedge clk);
        // RX_packet_data = 8'b00000001;
        // store_RX_packet_data = 1;
        // @(negedge clk);
        // RX_packet_data = 2;
        // @(negedge clk);
        // RX_packet_data = 3;
        // @(negedge clk);
        // RX_packet_data = 4;
        // @(negedge clk);
        // RX_packet_data = 5;
        // @(negedge clk);
        // store_RX_packet_data = 0;
        // get_RX_data = 1;
        // @(negedge clk);
        // @(negedge clk);
        // @(negedge clk);
        // @(negedge clk);
        // @(negedge clk);

        $finish;
    end
endmodule

/* verilator coverage_on */

