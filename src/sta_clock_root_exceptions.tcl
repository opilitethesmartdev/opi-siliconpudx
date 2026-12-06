# Per-pin exceptions for the dedicated GF180 CTS register-clock root.
# The CLKBUF_16 root drives first-level CTS branches; its measured routed
# load is within the cell's Liberty characterization but exceeds the generic
# data-net fanout/capacitance limits. This changes STA limits only.
set clock_root_cell [get_cells -quiet clkbuf_0_clk_regs]
set clock_root_pin [get_pins -quiet clkbuf_0_clk_regs/Z]
if {[llength $clock_root_cell] == 1} {
    set_max_fanout 16 $clock_root_cell
}
if {[llength $clock_root_pin] == 1} {
    set_max_capacitance 0.3 $clock_root_pin
}
