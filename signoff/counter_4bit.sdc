###############################################################################
# Created by write_sdc
###############################################################################
current_design counter_4bit
###############################################################################
# Timing Constraints
###############################################################################
create_clock -name clk -period 20.0000 [get_ports {clk}]
set_clock_uncertainty 0.2500 clk
set_propagated_clock [get_clocks {clk}]
set_input_delay 4.0000 -clock [get_clocks {clk}] -add_delay [get_ports {en}]
set_input_delay 4.0000 -clock [get_clocks {clk}] -add_delay [get_ports {rst_n}]
set_output_delay 4.0000 -clock [get_clocks {clk}] -add_delay [get_ports {count[0]}]
set_output_delay 4.0000 -clock [get_clocks {clk}] -add_delay [get_ports {count[1]}]
set_output_delay 4.0000 -clock [get_clocks {clk}] -add_delay [get_ports {count[2]}]
set_output_delay 4.0000 -clock [get_clocks {clk}] -add_delay [get_ports {count[3]}]
###############################################################################
# Environment
###############################################################################
set_load -pin_load 0.0334 [get_ports {count[3]}]
set_load -pin_load 0.0334 [get_ports {count[2]}]
set_load -pin_load 0.0334 [get_ports {count[1]}]
set_load -pin_load 0.0334 [get_ports {count[0]}]
set_input_transition 0.1500 [get_ports {en}]
set_input_transition 0.1500 [get_ports {rst_n}]
###############################################################################
# Design Rules
###############################################################################
