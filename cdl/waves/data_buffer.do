onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /tb_data_buffer/clk
add wave -noupdate /tb_data_buffer/n_rst
add wave -noupdate -divider Test
add wave -noupdate /tb_data_buffer/#ublk#230768914#110/test_name
add wave -noupdate -divider Inputs
add wave -noupdate /tb_data_buffer/flush
add wave -noupdate /tb_data_buffer/clear
add wave -noupdate /tb_data_buffer/store_RX_packet_data
add wave -noupdate /tb_data_buffer/store_TX_data
add wave -noupdate /tb_data_buffer/get_RX_data
add wave -noupdate /tb_data_buffer/get_TX_packet_data
add wave -noupdate -radix unsigned /tb_data_buffer/RX_packet_data
add wave -noupdate -radix unsigned /tb_data_buffer/TX_data
add wave -noupdate -divider Outputs
add wave -noupdate -radix unsigned /tb_data_buffer/RX_data
add wave -noupdate -radix unsigned /tb_data_buffer/TX_packet_data
add wave -noupdate -radix unsigned /tb_data_buffer/buffer_occupancy
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {6014776 ps} 0}
quietly wave cursor active 1
configure wave -namecolwidth 150
configure wave -valuecolwidth 122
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
configure wave -timelineunits ns
update
WaveRestoreZoom {0 ps} {8977500 ps}
