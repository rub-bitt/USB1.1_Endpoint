onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /tb_usb_top_level/clk
add wave -noupdate /tb_usb_top_level/n_rst
add wave -noupdate /tb_usb_top_level/test_name
add wave -noupdate /tb_usb_top_level/BFM/bus_state.current_addr_transaction_num
add wave -noupdate /tb_usb_top_level/hsel
add wave -noupdate /tb_usb_top_level/hwrite
add wave -noupdate /tb_usb_top_level/hresp
add wave -noupdate /tb_usb_top_level/hready
add wave -noupdate /tb_usb_top_level/dp_in
add wave -noupdate /tb_usb_top_level/dm_in
add wave -noupdate /tb_usb_top_level/D_mode
add wave -noupdate /tb_usb_top_level/dp_out
add wave -noupdate /tb_usb_top_level/dm_out
add wave -noupdate /tb_usb_top_level/haddr
add wave -noupdate /tb_usb_top_level/htrans
add wave -noupdate /tb_usb_top_level/hsize
add wave -noupdate /tb_usb_top_level/hrdata
add wave -noupdate /tb_usb_top_level/hwdata
add wave -noupdate /tb_usb_top_level/hburst
add wave -noupdate /tb_usb_top_level/test_data
add wave -noupdate /tb_usb_top_level/DUT/TX/dc/data_clk
add wave -noupdate /tb_usb_top_level/DUT/TX/TX_packet
add wave -noupdate /tb_usb_top_level/DUT/TX/buffer_occupancy
add wave -noupdate /tb_usb_top_level/DUT/TX/TX_packet_data
add wave -noupdate /tb_usb_top_level/DUT/TX/get_TX_packet_data
add wave -noupdate /tb_usb_top_level/DUT/TX/TX_transfer_active
add wave -noupdate /tb_usb_top_level/DUT/TX/TX_error
add wave -noupdate /tb_usb_top_level/DUT/AHB/state
add wave -noupdate /tb_usb_top_level/DUT/AHB/next_state
add wave -noupdate /tb_usb_top_level/DUT/AHB/store_tx_data
add wave -noupdate /tb_usb_top_level/DUT/AHB/tx_data
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {11455000 ps} 0}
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
WaveRestoreZoom {11565391 ps} {11695781 ps}
