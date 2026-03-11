`timescale 1ns / 10ps
/* verilator coverage_off */

module tb_USB_TX ();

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

    logic [2:0] TX_packet;
    logic [6:0] buffer_occupancy;
    logic [7:0] TX_packet_data;
    logic get_TX_packet_data, TX_error, dp_out, dm_out, TX_transfer_active;

    USB_TX #() DUT (.*);

    initial begin
        n_rst = 1;
        TX_packet = 0;
        buffer_occupancy = 0;
        TX_packet_data = 0;
        reset_dut;
        TX_packet = 1;
        TX_packet_data = 8'b10101010;
        buffer_occupancy = 1;
        #(1700ns);
        buffer_occupancy = 0;
        #(1700ns);
        $finish;
    end
endmodule

/* verilator coverage_on */

