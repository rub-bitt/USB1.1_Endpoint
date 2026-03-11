`timescale 1ns / 10ps
/* verilator coverage_off */

module tb_usb_top_level ();

    localparam CLK_PERIOD = 10ns;

    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars;
    end

    logic clk, n_rst, hsel, hwrite, hresp, hready, dp_in, dm_in, D_mode, dp_out, dm_out;
    logic [3:0] haddr;
    logic [2:0] htrans;
    logic [1:0] hsize;
    logic [31:0] hrdata, hwdata;
    string test_name;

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

    task enqueue_read ( input logic [3:0] addr, input logic [1:0] size, input logic [31:0] exp_read );
        logic [31:0] data [];
        begin
            data = new [1];
            data[0] = exp_read;
            BFM.enqueue_transaction(1'b1, 1'b0, addr, data, 1'b0, {1'b0, size}, 3'b0, 1'b1);
        end
    endtask

    task enqueue_write ( input logic [3:0] addr, input logic [1:0] size, input logic [31:0] wdata );
        logic [31:0] data [];
        begin
            data = new [1];
            data[0] = wdata;
            BFM.enqueue_transaction(1'b1, 1'b1, addr, data, 1'b0, {2'b0, size}, 3'b0, 1'b0);
        end
    endtask

    task execute_transactions (input int num_transactions);
        BFM.run_transactions(num_transactions);
    endtask

    task finish_transactions();
        BFM.wait_done();
    endtask
    


    logic [63:0][7:0] test_data;

    usb_top_level #() DUT (.*);

    initial begin
        n_rst = 1;

        
        reset_dut;

        test_data = 0;


        // test_name = "RX ACK TEST";
        // send_packet(.pid_byte(8'b11010010), .num_bytes(0), .data(0), .data_period(83.33ns));
        // enqueue_read(.addr(4), .size(2), .exp_read(8));
        // execute_transactions(.num_transactions(1));
        // finish_transactions();

        // test_name = "RX IN TEST";
        // send_packet(.pid_byte(8'b01101001), .num_bytes(0), .data(0), .data_period(83.33ns));
        // enqueue_read(.addr(4), .size(2), .exp_read(2));
        // execute_transactions(.num_transactions(1));
        // finish_transactions();

        // test_name = "RX OUT TEST";
        // send_packet(.pid_byte(8'b11100001), .num_bytes(0), .data(0), .data_period(83.33ns));
        // enqueue_read(.addr(4), .size(2), .exp_read(4));
        // execute_transactions(.num_transactions(1));
        // finish_transactions();

        

        // test_name = "RX DATA0 1 BYTE TEST";
        // test_data[0] = 8'h3e;
        // send_packet(.pid_byte(8'b11000011), .num_bytes(1), .data(test_data), .data_period(83.33ns));
        // enqueue_read(.addr(4), .size(2), .exp_read(16));
        // enqueue_read(.addr(8), .size(1), .exp_read(1));
        // enqueue_read(.addr(0), .size(1), .exp_read(8'h3e));
        // execute_transactions(.num_transactions(3));
        // finish_transactions();

        // test_name = "Flush Test";
        // enqueue_write(.addr(4'hd), .size(0), .wdata(1));
        // execute_transactions(.num_transactions(1));
        // finish_transactions();

        // test_name = "RX DATA1 1 BYTE TEST";
        // test_data[0] = 8'h3e;
        // send_packet(.pid_byte(8'b01001011), .num_bytes(1), .data(test_data), .data_period(83.33ns));
        // enqueue_read(.addr(4), .size(2), .exp_read(32));
        // enqueue_read(.addr(8), .size(1), .exp_read(1));
        // enqueue_read(.addr(0), .size(1), .exp_read(8'h3e));
        // execute_transactions(.num_transactions(3));
        // finish_transactions();

        // enqueue_write(.addr(4'hd), .size(0), .wdata(1));
        // execute_transactions(.num_transactions(1));
        // finish_transactions();

        // test_name = "RX DATA0 64 BYTE TEST";
        // for(int i; i < 64; i++) begin
        //     test_data[i] = i;
        // end
        // send_packet(.pid_byte(8'b11000011), .num_bytes(64), .data(test_data), .data_period(83.33ns));
        // enqueue_read(.addr(4), .size(2), .exp_read(8));
        // enqueue_read(.addr(8), .size(1), .exp_read(64));
        // enqueue_read(.addr(0), .size(1), .exp_read(data[3:0]));
        // execute_transactions(.num_transactions(3));
        // finish_transactions();

        // enqueue_write(.addr(4'hd), .size(0), .wdata(1));
        // execute_transactions(.num_transactions(1));
        // finish_transactions();

        // test_name = "RX DATA1 64 BYTE TEST";
        // send_packet(.pid_byte(8'b01001011), .num_bytes(64), .data(test_data), .data_period(83.33ns));
        // enqueue_read(.addr(4), .size(2), .exp_read(32));
        // enqueue_read(.addr(8), .size(1), .exp_read(64));
        // enqueue_read(.addr(0), .size(1), .exp_read(data[3:0]));
        // execute_transactions(.num_transactions(3));
        // finish_transactions();

        // enqueue_write(.addr(4'hd), .size(0), .wdata(1));
        // execute_transactions(.num_transactions(1));
        // finish_transactions();
        

        test_name = "TX ACK TEST";
        enqueue_write(.addr(4'hc), .size(2'h0), .wdata(32'h3));
        execute_transactions(.num_transactions(1));
        finish_transactions();
        #(100ns);
        enqueue_write(.addr(4'hc), .size(2'h0), .wdata(32'h0));
        execute_transactions(.num_transactions(1));
        finish_transactions();
        #(1500ns);

        test_name = "TX NAK TEST";
        enqueue_write(.addr(4'hc), .size(0), .wdata(4));
        execute_transactions(.num_transactions(1));
        finish_transactions();
        #(100ns);
        enqueue_write(.addr(4'hc), .size(2'h0), .wdata(32'h0));
        execute_transactions(.num_transactions(1));
        finish_transactions();
        #(1500ns);

        test_name = "TX STALL TEST";
        enqueue_write(.addr(4'hc), .size(0), .wdata(5));
        execute_transactions(.num_transactions(1));
        finish_transactions();
        #(100ns);
        enqueue_write(.addr(4'hc), .size(2'h0), .wdata(32'h0));
        execute_transactions(.num_transactions(1));
        finish_transactions();
        #(1500ns);

        test_name = "TX DATA0 1 BYTE TEST";
        enqueue_write(.addr(4'h0), .size(0), .wdata(8'hff));
        enqueue_write(.addr(4'hc), .size(0), .wdata(8'h1));
        execute_transactions(.num_transactions(2));
        finish_transactions();
        #(100ns);
        enqueue_write(.addr(4'hc), .size(2'h0), .wdata(32'h0));
        execute_transactions(.num_transactions(1));
        finish_transactions();
        #(4500ns);

        test_name = "TX ERROR TEST";
        enqueue_write(.addr(4'hc), .size(0), .wdata(8'h1));
        execute_transactions(.num_transactions(1));
        finish_transactions();
        #(100ns);
        enqueue_write(.addr(4'hc), .size(2'h0), .wdata(32'h0));
        execute_transactions(.num_transactions(1));
        finish_transactions();
        #(1500ns);

        enqueue_read(.addr(4'h7), .size(0), .exp_read(1));
        execute_transactions(.num_transactions(1));
        finish_transactions();

        test_name = "DATA0 16 BYTE TX";
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'h0001));
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'h000f));
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'h00ff));
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'hffff));
        enqueue_write(.addr(4'hc), .size(0), .wdata(8'h1));
        execute_transactions(.num_transactions(5));
        finish_transactions();
        #(100ns);
        enqueue_write(.addr(4'hc), .size(2'h0), .wdata(32'h0));
        execute_transactions(.num_transactions(1));
        finish_transactions();
        #(20000ns);

        test_name = "DATA1 16 BYTE TX";
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'h0001));
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'h000f));
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'h00ff));
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'hffff));
        enqueue_write(.addr(4'hc), .size(0), .wdata(8'h2));
        execute_transactions(.num_transactions(5));
        finish_transactions();
        #(100ns);
        enqueue_write(.addr(4'hc), .size(2'h0), .wdata(32'h0));
        execute_transactions(.num_transactions(1));
        finish_transactions();
        #(20000ns);

        test_name = "DATA0 64 BYTE TX";
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'h0000));
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'h11111111));
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'h22222222));
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'h33333333));
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'h44444444));
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'h55555555));
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'h6666));
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'h7777));
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'h88888));
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'h9));
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'haaaaaa));
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'hbbbbb));
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'hccccc));
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'hddd));
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'h0eee));
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'hffff));
        enqueue_write(.addr(4'hc), .size(0), .wdata(8'h1));
        execute_transactions(.num_transactions(17));
        finish_transactions();
        #(100ns);
        enqueue_write(.addr(4'hc), .size(2'h0), .wdata(32'h0));
        execute_transactions(.num_transactions(1));
        finish_transactions();
        #(80000ns);

        test_name = "DATA1 64 BYTE TX";
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'h0000));
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'h11111111));
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'h22222222));
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'h33333333));
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'h44444444));
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'h55555555));
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'h6666));
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'h7777));
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'h88888));
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'h9));
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'haaaaaa));
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'hbbbbb));
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'hccccc));
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'hddd));
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'h0eee));
        enqueue_write(.addr(4'h0), .size(2), .wdata(32'hffff));
        enqueue_write(.addr(4'hc), .size(0), .wdata(8'h2));
        execute_transactions(.num_transactions(17));
        finish_transactions();
        #(100ns);
        enqueue_write(.addr(4'hc), .size(2'h0), .wdata(32'h0));
        execute_transactions(.num_transactions(1));
        finish_transactions();
        #(80000ns);




        

        $finish;
    end
endmodule

/* verilator coverage_on */

