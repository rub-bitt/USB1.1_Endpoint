`timescale 1ns / 10ps

module decoder(
    input logic clk, n_rst, shift_enable, dp_sync, eop,
    output logic d_dec
);
    logic ed, next_ed, mid;
    always_ff @(posedge clk, negedge n_rst) begin
        if(n_rst == 0) begin
            mid <= 0;
            ed <= 0;
        end
        else begin
            mid <= dp_sync;
            ed <= next_ed;
        end
    end
    always_comb begin
        if(shift_enable) begin
            if(eop)
                next_ed = 1;
            else
                next_ed = mid;
        end
        else 
            next_ed = ed;
    end
    
    assign d_dec = !(mid ^ ed);



endmodule
