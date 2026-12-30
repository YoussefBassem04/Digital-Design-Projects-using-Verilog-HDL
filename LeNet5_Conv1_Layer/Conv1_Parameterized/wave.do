onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -radix ufixed /tb_conv1_top/clk
add wave -noupdate -radix ufixed /tb_conv1_top/rst
add wave -noupdate -radix ufixed /tb_conv1_top/start
add wave -noupdate -radix ufixed /tb_conv1_top/busy
add wave -noupdate -radix ufixed /tb_conv1_top/done
add wave -noupdate /tb_conv1_top/dut/u_fsm/state
add wave -noupdate {/tb_conv1_top/dut/channels[0]/active/u_channel/row_pixels}
add wave -noupdate {/tb_conv1_top/dut/channels[0]/active/u_channel/o_q32}
add wave -noupdate -radix ufixed /tb_conv1_top/out_valid
add wave -noupdate -radix ufixed -childformat {{{/tb_conv1_top/out_index[9]} -radix ufixed} {{/tb_conv1_top/out_index[8]} -radix ufixed} {{/tb_conv1_top/out_index[7]} -radix ufixed} {{/tb_conv1_top/out_index[6]} -radix ufixed} {{/tb_conv1_top/out_index[5]} -radix ufixed} {{/tb_conv1_top/out_index[4]} -radix ufixed} {{/tb_conv1_top/out_index[3]} -radix ufixed} {{/tb_conv1_top/out_index[2]} -radix ufixed} {{/tb_conv1_top/out_index[1]} -radix ufixed} {{/tb_conv1_top/out_index[0]} -radix ufixed}} -subitemconfig {{/tb_conv1_top/out_index[9]} {-radix ufixed} {/tb_conv1_top/out_index[8]} {-radix ufixed} {/tb_conv1_top/out_index[7]} {-radix ufixed} {/tb_conv1_top/out_index[6]} {-radix ufixed} {/tb_conv1_top/out_index[5]} {-radix ufixed} {/tb_conv1_top/out_index[4]} {-radix ufixed} {/tb_conv1_top/out_index[3]} {-radix ufixed} {/tb_conv1_top/out_index[2]} {-radix ufixed} {/tb_conv1_top/out_index[1]} {-radix ufixed} {/tb_conv1_top/out_index[0]} {-radix ufixed}} /tb_conv1_top/out_index
add wave -noupdate -radix ufixed -childformat {{{/tb_conv1_top/out_ch0[31]} -radix ufixed} {{/tb_conv1_top/out_ch0[30]} -radix ufixed} {{/tb_conv1_top/out_ch0[29]} -radix ufixed} {{/tb_conv1_top/out_ch0[28]} -radix ufixed} {{/tb_conv1_top/out_ch0[27]} -radix ufixed} {{/tb_conv1_top/out_ch0[26]} -radix ufixed} {{/tb_conv1_top/out_ch0[25]} -radix ufixed} {{/tb_conv1_top/out_ch0[24]} -radix ufixed} {{/tb_conv1_top/out_ch0[23]} -radix ufixed} {{/tb_conv1_top/out_ch0[22]} -radix ufixed} {{/tb_conv1_top/out_ch0[21]} -radix ufixed} {{/tb_conv1_top/out_ch0[20]} -radix ufixed} {{/tb_conv1_top/out_ch0[19]} -radix ufixed} {{/tb_conv1_top/out_ch0[18]} -radix ufixed} {{/tb_conv1_top/out_ch0[17]} -radix ufixed} {{/tb_conv1_top/out_ch0[16]} -radix ufixed} {{/tb_conv1_top/out_ch0[15]} -radix ufixed} {{/tb_conv1_top/out_ch0[14]} -radix ufixed} {{/tb_conv1_top/out_ch0[13]} -radix ufixed} {{/tb_conv1_top/out_ch0[12]} -radix ufixed} {{/tb_conv1_top/out_ch0[11]} -radix ufixed} {{/tb_conv1_top/out_ch0[10]} -radix ufixed} {{/tb_conv1_top/out_ch0[9]} -radix ufixed} {{/tb_conv1_top/out_ch0[8]} -radix ufixed} {{/tb_conv1_top/out_ch0[7]} -radix ufixed} {{/tb_conv1_top/out_ch0[6]} -radix ufixed} {{/tb_conv1_top/out_ch0[5]} -radix ufixed} {{/tb_conv1_top/out_ch0[4]} -radix ufixed} {{/tb_conv1_top/out_ch0[3]} -radix ufixed} {{/tb_conv1_top/out_ch0[2]} -radix ufixed} {{/tb_conv1_top/out_ch0[1]} -radix ufixed} {{/tb_conv1_top/out_ch0[0]} -radix ufixed}} -subitemconfig {{/tb_conv1_top/out_ch0[31]} {-radix ufixed} {/tb_conv1_top/out_ch0[30]} {-radix ufixed} {/tb_conv1_top/out_ch0[29]} {-radix ufixed} {/tb_conv1_top/out_ch0[28]} {-radix ufixed} {/tb_conv1_top/out_ch0[27]} {-radix ufixed} {/tb_conv1_top/out_ch0[26]} {-radix ufixed} {/tb_conv1_top/out_ch0[25]} {-radix ufixed} {/tb_conv1_top/out_ch0[24]} {-radix ufixed} {/tb_conv1_top/out_ch0[23]} {-radix ufixed} {/tb_conv1_top/out_ch0[22]} {-radix ufixed} {/tb_conv1_top/out_ch0[21]} {-radix ufixed} {/tb_conv1_top/out_ch0[20]} {-radix ufixed} {/tb_conv1_top/out_ch0[19]} {-radix ufixed} {/tb_conv1_top/out_ch0[18]} {-radix ufixed} {/tb_conv1_top/out_ch0[17]} {-radix ufixed} {/tb_conv1_top/out_ch0[16]} {-radix ufixed} {/tb_conv1_top/out_ch0[15]} {-radix ufixed} {/tb_conv1_top/out_ch0[14]} {-radix ufixed} {/tb_conv1_top/out_ch0[13]} {-radix ufixed} {/tb_conv1_top/out_ch0[12]} {-radix ufixed} {/tb_conv1_top/out_ch0[11]} {-radix ufixed} {/tb_conv1_top/out_ch0[10]} {-radix ufixed} {/tb_conv1_top/out_ch0[9]} {-radix ufixed} {/tb_conv1_top/out_ch0[8]} {-radix ufixed} {/tb_conv1_top/out_ch0[7]} {-radix ufixed} {/tb_conv1_top/out_ch0[6]} {-radix ufixed} {/tb_conv1_top/out_ch0[5]} {-radix ufixed} {/tb_conv1_top/out_ch0[4]} {-radix ufixed} {/tb_conv1_top/out_ch0[3]} {-radix ufixed} {/tb_conv1_top/out_ch0[2]} {-radix ufixed} {/tb_conv1_top/out_ch0[1]} {-radix ufixed} {/tb_conv1_top/out_ch0[0]} {-radix ufixed}} /tb_conv1_top/out_ch0
add wave -noupdate -radix ufixed /tb_conv1_top/out_ch1
add wave -noupdate -radix ufixed /tb_conv1_top/out_ch2
add wave -noupdate -radix ufixed /tb_conv1_top/out_ch3
add wave -noupdate -radix ufixed /tb_conv1_top/out_ch4
add wave -noupdate -radix ufixed /tb_conv1_top/out_ch5
add wave -noupdate -radix ufixed /tb_conv1_top/out_channel
add wave -noupdate -radix ufixed /tb_conv1_top/received
add wave -noupdate -radix ufixed /tb_conv1_top/errors
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {173902 ps} 0}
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
WaveRestoreZoom {44291 ps} {368653 ps}
