# Limits for the GF180 CLKBUF_16 used as the register-clock tree root.
# set_max_fanout accepts Liberty cells (not netlist instances or pins).
# This exception is limited to this clock-buffer master; it does not relax
# fanout constraints on ordinary logic cells.
set clock_root_lib_cells [get_lib_cells -quiet gf180mcu_fd_sc_mcu7t5v0__clkbuf_16]
if {[llength $clock_root_lib_cells] > 0} {
    set_max_fanout 16 $clock_root_lib_cells
}

# The capacitance exception is limited to this one routed CTS root output.
set clock_root_pin [get_pins -quiet clkbuf_0_clk_regs/Z]
if {[llength $clock_root_pin] == 1} {
    set_max_capacitance 0.3 $clock_root_pin
}
