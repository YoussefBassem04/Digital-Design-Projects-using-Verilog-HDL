vlib work
vlog *.sv
vsim -voptargs=+ work.DSP48A1_tb

add wave -radix hexadecimal *
add wave -radix hexadecimal -position insertpoint  \
sim:/DSP48A1_tb/uut/OPMODE_REG \
sim:/DSP48A1_tb/uut/A0_REG \
sim:/DSP48A1_tb/uut/B0_REG \
sim:/DSP48A1_tb/uut/D_REG \
sim:/DSP48A1_tb/uut/C_REG \
sim:/DSP48A1_tb/uut/B_SEL \
sim:/DSP48A1_tb/uut/A_STG1 \
sim:/DSP48A1_tb/uut/B_STG1 \
sim:/DSP48A1_tb/uut/C_STG1 \
sim:/DSP48A1_tb/uut/D_STG1 \
sim:/DSP48A1_tb/uut/B_D_PRE_ADDER_SUB \
sim:/DSP48A1_tb/uut/B_STG1_SEL \
sim:/DSP48A1_tb/uut/A1_REG \
sim:/DSP48A1_tb/uut/B1_REG \
sim:/DSP48A1_tb/uut/A_STG2 \
sim:/DSP48A1_tb/uut/B_STG2 \
sim:/DSP48A1_tb/uut/A_B_MUL \
sim:/DSP48A1_tb/uut/CYI_SEL \
sim:/DSP48A1_tb/uut/M_REG \
sim:/DSP48A1_tb/uut/CYI \
sim:/DSP48A1_tb/uut/X_SEL \
sim:/DSP48A1_tb/uut/Z_SEL \
sim:/DSP48A1_tb/uut/M_SEL \
sim:/DSP48A1_tb/uut/CIN \
sim:/DSP48A1_tb/uut/X_Z_POST_ADDER_SUB \
sim:/DSP48A1_tb/uut/COUT \
sim:/DSP48A1_tb/uut/P_REG \
sim:/DSP48A1_tb/uut/CYO
run -all