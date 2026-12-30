vlib work
vlog -sv rtl/mult_acc_1stage.sv rtl/conv1_coeff_rom.sv rtl/convcore5.sv rtl/conv1_channel_top.sv rtl/conv1_image_rom.sv rtl/conv1_fsm.sv rtl/conv1_top.sv sim/tb_conv1_top.sv
vsim -voptargs=+acc work.tb_conv1_top
do wave.do

run -all