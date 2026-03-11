`timescale 1ns / 10ps

module eop_detector(
    input logic dp_sync,dm_sync,
    output logic eop
);
    assign eop = ~(dp_sync | dm_sync);
    

endmodule
