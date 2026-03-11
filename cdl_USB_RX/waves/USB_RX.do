onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /tb_USB_RX/clk
add wave -noupdate /tb_USB_RX/n_rst
add wave -noupdate /tb_USB_RX/dp_in
add wave -noupdate /tb_USB_RX/dm_in
add wave -noupdate /tb_USB_RX/rx_data_ready
add wave -noupdate /tb_USB_RX/rx_transfer_active
add wave -noupdate /tb_USB_RX/rx_error
add wave -noupdate /tb_USB_RX/buffer_occupancy
add wave -noupdate /tb_USB_RX/flush
add wave -noupdate /tb_USB_RX/store_rx_packet_data
add wave -noupdate /tb_USB_RX/rx_packet
add wave -noupdate /tb_USB_RX/rx_packet_data
add wave -noupdate /tb_USB_RX/testcase
add wave -noupdate /tb_USB_RX/DUT/rcu/clk
add wave -noupdate /tb_USB_RX/DUT/rcu/n_rst
add wave -noupdate /tb_USB_RX/DUT/rcu/shift_enable
add wave -noupdate /tb_USB_RX/DUT/rcu/clear
add wave -noupdate /tb_USB_RX/DUT/rcu/rx_data_ready
add wave -noupdate /tb_USB_RX/DUT/rcu/eop
add wave -noupdate /tb_USB_RX/DUT/rcu/pid_err
add wave -noupdate /tb_USB_RX/DUT/rcu/rx_packet_data
add wave -noupdate /tb_USB_RX/DUT/rcu/buffer_occupancy
add wave -noupdate /tb_USB_RX/DUT/rcu/pid_set
add wave -noupdate /tb_USB_RX/DUT/rcu/rx_transfer_active
add wave -noupdate /tb_USB_RX/DUT/rcu/store_rx_packet_data
add wave -noupdate /tb_USB_RX/DUT/rcu/flush
add wave -noupdate /tb_USB_RX/DUT/rcu/rx_error
add wave -noupdate /tb_USB_RX/DUT/rcu/state
add wave -noupdate /tb_USB_RX/DUT/rcu/next_state
add wave -noupdate /tb_USB_RX/DUT/rcu/out
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {361906 ps} 0}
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
WaveRestoreZoom {0 ps} {8406564 ps}
