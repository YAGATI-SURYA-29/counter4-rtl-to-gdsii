current_design counter_4bit

# 50 MHz starter clock (20 ns period)
create_clock -name clk -period 20.0 [get_ports clk]

set_input_delay  4.0 -clock clk [get_ports {rst_n en}]
set_output_delay 4.0 -clock clk [get_ports {count[*]}]

set_input_transition 0.15 [get_ports {rst_n en}]
set_load 0.0334 [get_ports {count[*]}]
set_clock_uncertainty 0.25 [get_clocks clk]
