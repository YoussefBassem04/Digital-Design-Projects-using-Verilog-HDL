vlib work
vlog *.sv
vsim -voptargs=+ work.axi4_tb

add wave -radix Ufixed *
add wave -position insertpoint  \
sim:/axi4_tb/uut/ps_w \
sim:/axi4_tb/uut/ns_w \
sim:/axi4_tb/uut/mem_addr \
sim:/axi4_tb/uut/mem_wdata \
sim:/axi4_tb/uut/mem_en \
sim:/axi4_tb/uut/mem_we
add wave -position insertpoint  \
sim:/axi4_tb/uut/wlast_reg
add wave -radix Ufixed -position insertpoint  \
sim:/axi4_tb/uut/mem/ram
add wave -position insertpoint  \
sim:/axi4_tb/uut/ps_r \
sim:/axi4_tb/uut/ns_r
add wave -radix Ufixed -position insertpoint  \
sim:/axi4_tb/uut/i_r
add wave -position insertpoint  \
sim:/axi4_tb/uut/valid_addr_r
add wave -radix Ufixed -position insertpoint  \
sim:/axi4_tb/uut/base_addr_r
run -all
