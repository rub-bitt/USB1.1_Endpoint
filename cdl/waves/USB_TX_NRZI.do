onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /tb_USB_TX_NRZI/clk
add wave -noupdate /tb_USB_TX_NRZI/n_rst
add wave -noupdate -divider Inputs
add wave -noupdate /tb_USB_TX_NRZI/idle
add wave -noupdate /tb_USB_TX_NRZI/eop
add wave -noupdate /tb_USB_TX_NRZI/next_bit
add wave -noupdate -divider Outputs
add wave -noupdate /tb_USB_TX_NRZI/dp_out
add wave -noupdate /tb_USB_TX_NRZI/dm_out
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {124784 ps} 0}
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
configure wave -timelineunits ns
update
WaveRestoreZoom {0 ps} {147 ns}
