`timescale 1ns / 10ps
/* verilator coverage_off */

module tb_USB_RX ();

    localparam CLK_PERIOD = 10ns;
    localparam DATA_PERIOD = 80ns; // 1close to 12MHz

    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars;
    end

    logic clk, n_rst, dp_in, dm_in, rx_data_ready, rx_transfer_active, rx_error;
    logic [6:0] buffer_occupancy;
    logic flush, store_rx_packet_data;
    logic [3:0] rx_packet;
    logic [7:0] rx_packet_data;
    logic [3:0] testcase; //indicate which test case is in present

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
        n_rst = 1;
        @(posedge clk);
    end
    endtask

    USB_RX DUT(.clk(clk), .n_rst(n_rst), .dp_in(dp_in), .dm_in(dm_in),
        .buffer_occupancy(buffer_occupancy), .rx_data_ready(rx_data_ready),
        .rx_transfer_active(rx_transfer_active), .rx_error(rx_error), .flush(flush),
        .store_rx_packet_data(store_rx_packet_data), .rx_packet(rx_packet),
        .rx_packet_data(rx_packet_data));

    // Packet transmission task
    task send_serial_byte;
    input logic [7:0] data;
    logic last_bit;
    begin
        last_bit = 1'b1;
        for(int i = 0; i < 8; i = i + 1) begin
            if(data[i] == 1'b0) begin
                dp_in = ~last_bit;
                dm_in = last_bit;
                last_bit = ~last_bit;
            end 
            else begin
                dp_in = last_bit;
                dm_in = ~last_bit;
            end
        #(DATA_PERIOD);
        end
    end
    endtask

    // Send EOP
    task send_eop;
    begin
        dp_in = 1'b0;
        dm_in = 1'b0;
        #(2 * DATA_PERIOD);
        dp_in = 1'b1;
        dm_in = 1'b0;
    end
    endtask

    task run_test;
    input logic [7:0] pid, data1, data2, crc1, crc2;
    begin
        send_serial_byte(8'b10000000); // SYNC
        send_serial_byte(pid);
        send_serial_byte(data1); // data[7:0]
        send_serial_byte(data2); // data[8:15]
        send_serial_byte(crc1);
        send_serial_byte(crc2);
        send_eop();
        @(posedge clk);
    end
    endtask

    task send_packet;
        input [7:0] pid_byte;
        input [6:0] num_bytes;
        input [63:0][7:0] data;
        input time data_period;
        integer i;
        integer j;
        begin
            static int sync_byte = 8'b10000000;
            @(negedge clk);
            dp_in = 1;
            dm_in = 0;
            #(data_period);
            for(i = 0;i < 8; i++) begin
                dp_in = sync_byte[i] ? dp_in : ~dp_in;
                dm_in = sync_byte[i] ? dm_in : ~dm_in;
                #(data_period);
            end
            for(i = 0;i < 8; i++) begin
                dp_in = pid_byte[i] ? dp_in : ~dp_in;
                dm_in = pid_byte[i] ? dm_in : ~dm_in;
                #(data_period);
            end
            for(i = 0;i < num_bytes; i++) begin
                for(j = 0; j < 8; j++) begin
                    dp_in = data[i][j] ? dp_in : ~dp_in;
                    dm_in = data[i][j] ? dm_in : ~dm_in;
                    #(data_period);
                end
            end
            dp_in = 0;
            dm_in = 0;
            #(data_period);
            #(data_period);
        end
    endtask

    initial begin
        n_rst = 1;
        dp_in = 1;
        dm_in = 0;
        buffer_occupancy = 0;
        @(posedge clk);
        reset_dut;
        // Test cases from the verification plan
        // 1. Valid IN token
        // testcase = 4'd1;
        // $display("Testcases %d", testcase);
        // run_test(8'b01101001, 8'b0, 8'b1, 8'b0, 8'b0);
        // if(rx_packet != 4'b1001)
        //     $display("FAILED: rx_packet should be 1001 but got %b",
        //     rx_packet);
        // if(store_rx_packet_data != 0)
        //     $display("FAILED: store_rx_packet_data should be 0 but got %b",
        //     store_rx_packet_data);
        // if(rx_error == 1)
        //     $display("FAILED: rx_error incorrect");
        send_packet(8'b01101001, 0, 0, 83.333);

        // 2. Valid OUT token
        testcase = 4'd2;
        $display("Testcases %d", testcase);
        run_test(8'b11100001, 8'b0, 8'b1, 8'b0, 8'b0);
        if(rx_packet != 4'b0001)
            $display("FAILED: rx_packet should be 0001 but got %b",
            rx_packet);
        if(store_rx_packet_data != 0)
            $display("FAILED: store_rx_packet_data should be 0 but got %b",
            store_rx_packet_data);
        if(rx_error == 1)
            $display("FAILED: rx_error incorrect");

        // 3. ACK reception
        testcase = 4'd3;
        $display("Testcases %d", testcase);
        run_test(8'b11010010, 8'b0, 8'b0, 8'b0, 8'b0);
        if(rx_packet != 4'b0010)
            $display("FAILED: rx_packet should be 0010 but got %b",
            rx_packet);
        if(store_rx_packet_data != 0)
            $display("FAILED: store_rx_packet_data should be 0 but got %b",
            store_rx_packet_data);
        if(rx_error == 1)
            $display("FAILED: rx_error incorrect");

        // 4. DATA0 with 1-byte payload
        testcase = 4'd4;
        $display("Testcases %d", testcase);
        run_test(8'b11000011, 8'b10101010, 8'b0, 8'b11111111, 8'b0);
        if(rx_packet != 4'b0011)
            $display("FAILED: rx_packet should be 0011 but got %b",
            rx_packet);
        if(store_rx_packet_data != 1)
            $display("FAILED: store_rx_packet_data should be 1 but got %b",
            store_rx_packet_data);
        if(rx_error == 1)
            $display("FAILED: rx_error incorrect");

        // 5. DATA1 with 1-byte payload
        testcase = 4'd5;
        $display("Testcases %d", testcase);
        run_test(8'b01001011, 8'b10111011, 8'b0, 8'b11111111, 8'b0);
        if(rx_packet != 4'b1011)
            $display("FAILED: rx_packet should be 1011 but got %b",
            rx_packet);
        if(store_rx_packet_data != 1)
            $display("FAILED: store_rx_packet_data should be 1 but got %b",
            store_rx_packet_data);
        if(rx_error == 1)
            $display("FAILED: rx_error incorrect");

        // 6. NRZI decoding validation (DATA0 PID = 0011 encoded as alternating bits)
        testcase = 4'd6;
        $display("Testcases %d", testcase);
        send_serial_byte(8'b11000011); // Should be decoded properly by DUT
        send_eop();
        @(posedge clk);
        $display("INFO: NRZI decoding test completed (manual verification in waveform suggested)");

        // 7. Invalid PID
        testcase = 4'd7;
        $display("Testcases %d", testcase);
        run_test(8'b0, 8'b10101010, 8'b0, 8'b11111111, 8'b0);
        if(store_rx_packet_data != 0)
            $display("FAILED: store_rx_packet_data should be 0 but got %b",
            store_rx_packet_data);
        if(rx_error == 0)
            $display("FAILED: rx_error incorrect");

        // 8. Invalid sync field
        testcase = 4'd8;
        $display("Testcases %d", testcase);
        send_serial_byte(8'b11111111); // invalid SYNC
        send_eop();
        @(posedge clk);
        if(store_rx_packet_data != 0)
            $display("FAILED: store_rx_packet_data should be 0 but got %b",
            store_rx_packet_data);
        if(rx_error == 0)
            $display("FAILED: rx_error incorrect");

        // 9. Premature EOP
        testcase = 4'd9;
        $display("Testcases %d", testcase);
        send_serial_byte(8'b11000011); // PID
        send_eop();
        @(posedge clk);
        if(store_rx_packet_data != 0)
            $display("FAILED: store_rx_packet_data should be 0 but got %b",
            store_rx_packet_data);
        if(rx_error == 0)
            $display("FAILED: rx_error incorrect");

        // 10. Invalid token (wrong address)
        testcase = 4'd10;
        $display("Testcases %d", testcase);
        run_test(8'b11100001, 8'b11111111, 8'b11111111, 8'b0, 8'b0);
        if(store_rx_packet_data != 0)
            $display("FAILED: store_rx_packet_data should be 0 but got %b",
            store_rx_packet_data);
        if(rx_error == 0)
            $display("FAILED: rx_error incorrect");

        // 11. Invalid packet (bad CRC)
        testcase = 4'd11;
        $display("Testcases %d", testcase);
        run_test(8'b11000011, 8'b11001100, 8'b0, 8'b0, 8'b0);
        if(store_rx_packet_data != 0)
            $display("FAILED: store_rx_packet_data should be 0 but got %b",
            store_rx_packet_data);
        if(rx_error == 0)
            $display("FAILED: rx_error incorrect");

        // 12. Bit stuffing
        /*testcase = 4'd12;
        $display("Testcases %d", testcase);
        send_serial_byte(8'b11111111); // stuffed 0 after 6 1s
        send_eop();
        @(posedge clk);
        if(rx_packet_data != 10111111)
            $display("FAILED: rx_packet_data should be 01111110 but got %b",
            rx_packet_data);
        if(rx_error == 1)
            $display("FAILED: rx_error incorrect");*/
        $finish;
    end
endmodule
