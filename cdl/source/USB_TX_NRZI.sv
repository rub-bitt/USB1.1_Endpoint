`timescale 1ns / 10ps

module USB_TX_NRZI #(
    // parameters
) (
    input logic clk, 
    input logic n_rst,
    input logic idle,
    input logic eop,
    input logic next_bit,
    output logic dp_out,
    output logic dm_out
);

logic next_dp_out, next_dm_out;

always_ff @ (posedge clk, negedge n_rst) begin
    if(!n_rst) begin
        dp_out <= 1;
        dm_out <= 0;
    end
    else begin
        dp_out <= next_dp_out;
        dm_out <= next_dm_out;
    end
end

always_comb begin
    next_dp_out = dp_out;
    next_dm_out = dm_out;
    if(eop) begin
        next_dp_out = 0;
        next_dm_out = 0;
    end
    else if(idle) begin
        next_dp_out = 1;
        next_dm_out = 0;
    end
    else if(!next_bit) begin
        next_dp_out = !dp_out;
        next_dm_out = !dm_out;
    end
end



endmodule

