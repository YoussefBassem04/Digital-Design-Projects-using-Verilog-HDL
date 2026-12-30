# VCU118 125 MHz differential clock (period = 8 ns)

create_clock -period 2.5 -name clk [get_ports clk]

# Reset - center pushbutton
set_property PACKAGE_PIN BD23 [get_ports rst]
set_property IOSTANDARD LVCMOS18 [get_ports rst]