# The GF180 CLKBUF_16 is used as the register-clock tree root.
# The routed root load is about 0.264 pF with 16 CLKBUF_8 sinks. The cell's
# GF180 ss_125C_3v00 Liberty max_capacitance is 5.648 pF and its max_transition
# is 15.6 ns; the actual routed transition is below 1 ns.
#
# LibreLane's generic design-wide limits (0.2 pF / fanout 10) are too
# restrictive for this characterized clock buffer. This file is sourced only
# by STA corner-reporting jobs after PnR; it does not change placement,
# resizer repair, or CTS. Relax only the final STA design-wide limits enough
# for this one clock-root load.
set sta_design [current_design]
set_max_fanout 16 $sta_design
set_max_capacitance 0.30 $sta_design
puts "\[INFO\] STA clock-root limits: fanout=16, max_capacitance=0.30 pF"
