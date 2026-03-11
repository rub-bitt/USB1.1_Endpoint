`timescale 1ns / 10ps

/* verilator coverage_off */



module tb_ahb_sub ();



    localparam CLK_PERIOD = 10ns;

    localparam TIMEOUT = 1000;



    localparam BURST_SINGLE = 3'd0;

    localparam BURST_INCR   = 3'd1;

    localparam BURST_WRAP4  = 3'd2;

    localparam BURST_INCR4  = 3'd3;

    localparam BURST_WRAP8  = 3'd4;

    localparam BURST_INCR8  = 3'd5;

    localparam BURST_WRAP16 = 3'd6;

    localparam BURST_INCR16 = 3'd7;



    initial begin

        $dumpfile("waveform.fst");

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

        @(negedge clk);

        @(negedge clk);

    end

    endtask



    logic hsel;

    logic [3:0] haddr;

    logic [2:0] hsize;

    logic [2:0] hburst;

    logic [1:0] htrans;

    logic hwrite;

    logic [31:0] hwdata;

    logic [31:0] hrdata;

    logic hresp;

    logic hready;



    // bus model connections

    ahb_model_updated #(

        .ADDR_WIDTH(4),

        .DATA_WIDTH(4)

    ) BFM ( .clk(clk),

        // AHB-Subordinate Side

        .hsel(hsel),

        .haddr(haddr),

        .hsize(hsize),

        .htrans(htrans),

        .hburst(hburst),

        .hwrite(hwrite),

        .hwdata(hwdata),

        .hrdata(hrdata),

        .hresp(hresp),

        .hready(hready)

    );



   



    logic [3:0]rx_packet;

    logic rx_transfer_active, rx_error, rx_data_ready;

    logic [7:0]rx_data;

    logic tx_transfer_active, tx_error;

    logic [6:0]buffer_occupancy;



    logic [3:0]tx_packet;

    logic clear, get_rx_data, store_tx_data;

    logic [7:0]tx_data;

    logic D_mode;



    task initialize_tb ();

    begin

        rx_packet = '0;

        rx_transfer_active = 0;

        rx_error = 0;

        rx_data_ready = 0;

        rx_data = '0;



        tx_transfer_active = 0;

        tx_error = 0;

        buffer_occupancy = '0;



        

    end

    endtask



    ahb_sub a0(

        .clk(clk), .n_rst(n_rst),

        .rx_packet(rx_packet), .rx_error(rx_error), .rx_data_ready(rx_data_ready),

        .rx_transfer_active(rx_transfer_active), .rx_data(rx_data), 

        .tx_transfer_active(tx_transfer_active), 

        .buffer_occupancy(buffer_occupancy), 



        .tx_packet(tx_packet), .clear(clear), .get_rx_data(get_rx_data), .store_tx_data(store_tx_data),

        .tx_data(tx_data), .D_mode(D_mode), 

        .hsel(hsel), .haddr(haddr), .hwrite(hwrite), 

        .hwdata(hwdata), .hsize(hsize[1:0]), .htrans(htrans), .hready(hready), .hrdata(hrdata), .hresp(hresp), .tx_error(tx_error)

    );



    // Supporting Tasks

    task reset_model;

        BFM.reset_model();

    endtask



    // Read from a register without checking the value

    task enqueue_poll ( input logic [3:0] addr, input logic [1:0] size );

    logic [31:0] data [];

        begin

            data = new [1];

            data[0] = {32'hXXXX};

            //              Fields: hsel,  R/W, addr, data, exp err,         size, burst, chk prdata or not

            BFM.enqueue_transaction(1'b1, 1'b0, addr, data,    1'b0, {1'b0, size},  3'b0,            1'b0);

        end

    endtask



    // Read from a register until a requested value is observed

    task poll_until ( input logic [3:0] addr, input logic [1:0] size, input logic [31:0] data);

        int iters;

        begin

            for (iters = 0; iters < TIMEOUT; iters++) begin

                enqueue_poll(addr, size);

                execute_transactions(1);

                if(BFM.get_last_read() == data) break;

            end

            if(iters >= TIMEOUT) begin

                $error("Bus polling timeout hit.");

            end

        end

    endtask



    // Read Transaction, verifying a specific value is read

    task enqueue_read ( input logic [3:0] addr, input logic [1:0] size, input logic [31:0] exp_read );

        logic [31:0] data [];

        begin

            data = new [1];

            data[0] = exp_read;

            BFM.enqueue_transaction(1'b1, 1'b0, addr, data, 1'b0, {1'b0, size}, 3'b0, 1'b1);

        end

    endtask



    // Write Transaction

    task enqueue_write ( input logic [3:0] addr, input logic [1:0] size, input logic [31:0] wdata );

        logic [31:0] data [];

        begin

            data = new [1];

            data[0] = wdata;

            BFM.enqueue_transaction(1'b1, 1'b1, addr, data, 1'b0, {2'b0, size}, 3'b0, 1'b0);

        end

    endtask



    // Write Transaction Intended for a different subordinate from yours

    task enqueue_fakewrite ( input logic [3:0] addr, input logic [1:0] size, input logic [31:0] wdata );

        logic [31:0] data [];

        begin

            data = new [1];

            data[0] = wdata;

            BFM.enqueue_transaction(1'b0, 1'b1, addr, data, 1'b0, {1'b0, size}, 3'b0, 1'b0);

        end

    endtask



    // Create a burst read of size based on the burst type.

    // If INCR, burst size dependent on dynamic array size

    task enqueue_burst_read ( input logic [3:0] base_addr, input logic [1:0] size, input logic [2:0] burst, input logic [31:0] data [] );

        BFM.enqueue_transaction(1'b1, 1'b0, base_addr, data, 1'b0, {1'b0, size}, burst, 1'b1);

    endtask



    // Create a burst write of size based on the burst type.

    task enqueue_burst_write ( input logic [3:0] base_addr, input logic [1:0] size, input logic [2:0] burst, input logic [31:0] data [] );

        BFM.enqueue_transaction(1'b1, 1'b1, base_addr, data, 1'b0, {1'b0, size}, burst, 1'b1);

    endtask



    // Run n transactions, where a k-beat burst counts as k transactions.

    task execute_transactions (input int num_transactions);

        BFM.run_transactions(num_transactions);

    endtask



    // Finish the current transaction

    task finish_transactions();

        BFM.wait_done();

    endtask



    logic [31:0] data [];



    string test_name;

    initial begin

        n_rst = 1;



        initialize_tb();

        reset_model();

        reset_dut();



        // /****** EXAMPLE CODE ******/

        // // Always put data LSB-aligned. The model will automagically move bytes to their proper position.

        // enqueue_read(3'h1, 1'b0, 31'h00BB);

        // enqueue_write(3'h2, 1'b1, 31'h00BB);

        

        // // Example Burst Setup - Dynamic Array Required

        // data = new [8];

        // data = {32'h8888_8888, 32'h7777_7777,32'h6666_6666,32'h5555_5555,32'h4444_4444,32'h3333_3333,32'h2222_2222,32'h1111_1111};

        // enqueue_burst_read(4'hC, 1'b1, BURST_WRAP8, data);

        // execute_transactions(10); // Burst counts as 8 transactions for 8 beats

        // finish_transactions();

        // /****** EXAMPLE CODE ******/



        //read/write to data buffer (0x0)

        test_name = "write to 0x0";

        enqueue_write(4'h0, 2'b0, 32'h000000ab);//1 byte write



        enqueue_write(4'h0, 2'b1, 32'h0000abcd); //2 byte write



        enqueue_write(4'h0, 2'd2, 32'h12345678); //4 byte write



        execute_transactions(3);

        finish_transactions();

        @(negedge clk);

        

        test_name = "read buffer";

        rx_data = 8'h11;

        buffer_occupancy = 7'd1;

        enqueue_read(4'h0, 2'b0, 32'h00000011); //1 byte read

        execute_transactions(1);

        finish_transactions();

        

        rx_data = 8'h22;

        buffer_occupancy = 7'd2;

        enqueue_read(4'h0, 2'b1, 32'h00002222); //2 byte read

        // rx_data = 8'h44;

        // enqueue_read(4'h0, 2'd2, 32'h12345678); //4 byte read



        execute_transactions(1);

        finish_transactions();

        @(negedge clk);



        $finish;

    end

endmodule



/* verilator coverage_on */


