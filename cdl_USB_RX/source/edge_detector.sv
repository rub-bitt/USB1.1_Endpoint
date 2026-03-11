`timescale 1ns / 10ps

module edge_detector(
    input logic clk, n_rst, dp_sync,
    output logic clear
);
    logic mid, ed;
    always_ff @(posedge clk, negedge n_rst) begin
        if(n_rst == 0) begin
            mid <= 1;
            ed <= 1;
        end
        else begin
            mid <= dp_sync;
            ed <= mid;
        end
    end
    assign clear = mid ^ ed;


endmodule
