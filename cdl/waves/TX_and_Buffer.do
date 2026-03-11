onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /tb_TX_and_Buffer/clk
add wave -noupdate /tb_TX_and_Buffer/n_rst
add wave -noupdate /tb_TX_and_Buffer/DUT/TX/data_clk
add wave -noupdate -divider Test
add wave -noupdate /tb_TX_and_Buffer/#ublk#175710242#106/test_name
add wave -noupdate -divider Inputs
add wave -noupdate /tb_TX_and_Buffer/buffer_occupancy
add wave -noupdate /tb_TX_and_Buffer/DUT/TX/TX_packet_data
add wave -noupdate /tb_TX_and_Buffer/TX_packet
add wave -noupdate -divider Outputs
add wave -noupdate /tb_TX_and_Buffer/dp_out
add wave -noupdate /tb_TX_and_Buffer/dm_out
add wave -noupdate /tb_TX_and_Buffer/TX_transfer_active
add wave -noupdate /tb_TX_and_Buffer/DUT/TX/get_TX_packet_data
add wave -noupdate /tb_TX_and_Buffer/TX_error
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {23515000 ps} 0}
quietly wave cursor active 1
configure wave -namecolwidth 150
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ps
update
WaveRestoreZoom {0 ps} {26339250 ps}
