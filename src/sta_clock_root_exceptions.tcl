# Limits for the GF180 CLKBUF_16 used as the register-clock tree root.
# set_max_fanout resolves a Liberty cell name to its SDC Cell object. Pass the
# cell name as a pattern; an explicit get_lib_cells object is a different type.
# This exception is limited to this clock-buffer master.
set_max_fanout 16 gf180mcu_fd_sc_mcu7t5v0__clkbuf_16

# The capacitance exception is limited to this one routed CTS root output.
set clock_root_pin [get_pins -quiet clkbuf_0_clk_regs/Z]
if {[llength $clock_root_pin] == 1} {
    set_max_capacitance 0.3 $clock_root_pin
}
