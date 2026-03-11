`timescale 1ns / 10ps

module pid_detector(
    input logic clk, n_rst, flush, pid_set,
    input logic [7:0] rx_packet_data,
    output logic pid_err,
    output logic [3:0] rx_packet
);
    logic [7:0] next_pid, pid;
    
    always_ff @(posedge clk, negedge n_rst) begin
        if(n_rst == 0)
            pid <= 8'b1;
        else
            pid <= next_pid;
    end

    always_comb begin
        next_pid = pid;
        if(flush)
            next_pid = 8'b1;
        if(pid_set)
            next_pid = rx_packet_data;
    end
    assign rx_packet = pid[3:0];
    assign pid_err = !(rx_packet == 4'b0001 | rx_packet == 4'b1001 |
        rx_packet == 4'b0011 | rx_packet == 4'b1011 | rx_packet == 4'b0010 |
                       rx_packet == 4'b1010 | rx_packet == 4'b1110)  & (pid[7:4] != ~pid[3:0]);

endmodule
