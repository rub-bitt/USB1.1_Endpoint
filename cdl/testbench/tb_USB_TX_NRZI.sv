`timescale 1ns / 10ps
/* verilator coverage_off */

module tb_USB_TX_NRZI ();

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

    logic idle, eop, next_bit, dp_out, dm_out;
    USB_TX_NRZI #() DUT (.*);

    initial begin
        n_rst = 1;
        idle = 1;
        eop = 0;
        next_bit = 0;
        reset_dut;
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        idle = 0;
        @(negedge clk);
        @(negedge clk);
        next_bit = 1;
        @(negedge clk);
        @(negedge clk);
        next_bit = 0;
        @(negedge clk);
        @(negedge clk);
        eop = 1;
        @(negedge clk);
        @(negedge clk);
        
        

        $finish;
    end
endmodule

/* verilator coverage_on */

