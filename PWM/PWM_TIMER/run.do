vlib work
vlog *.sv
vsim work.pwm_timer_tb
add wave -radix Ufixed *
add wave -radix Ufixed -position insertpoint  \
sim:/pwm_timer_tb/uut/main_counter
add wave -radix Ufixed -position insertpoint  \
sim:/pwm_timer_tb/uut/clk_div 
add wave -radix Ufixed -position insertpoint  \
sim:/pwm_timer_tb/uut/ctrl_reg \
sim:/pwm_timer_tb/uut/divisor_reg \
sim:/pwm_timer_tb/uut/period_reg \
sim:/pwm_timer_tb/uut/dc_reg
add wave -radix Ufixed -position insertpoint  \
sim:/pwm_timer_tb/uut/o_wb_data_reg

run -all