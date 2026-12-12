# GF180 SRAM-aware PDN configuration.
source $::env(SCRIPTS_DIR)/openroad/common/pdn_cfg.tcl

# N-oriented SRAMs have horizontal Metal3 PG pin shapes. The vertical PDN
# layer crosses those shapes and provides the macro power connections.
define_pdn_grid \
    -macro \
    -instances { \
        sram.esram_b.dp_sram \
        sram.esram_d.dp_sram \
        } \
    -name sram_grid_horizontal_pins \
    -starts_with POWER \
    -grid_over_pg_pins \
    -halo "$::env(PDN_HORIZONTAL_HALO) $::env(PDN_VERTICAL_HALO)"

add_pdn_connect \
    -grid sram_grid_horizontal_pins \
    -layers "$::env(PDN_VERTICAL_LAYER) Metal3"

# W-oriented SRAMs rotate their Metal3 PG pin shapes into vertical shapes.
# OpenROAD's rotated-macro pattern uses a boundary grid: the pin geometry is
# not a suitable grid region after the quarter-turn transformation.
define_pdn_grid \
    -macro \
    -orient {W} \
    -instances { \
        sram.esram_a.dp_sram \
        sram.esram_c.dp_sram \
        } \
    -name sram_grid_vertical_pins \
    -starts_with POWER \
    -grid_over_boundary \
    -halo "$::env(PDN_HORIZONTAL_HALO) $::env(PDN_VERTICAL_HALO)"

# Boundary grids do not inherit the macro PG pin geometry. Add horizontal
# straps explicitly so they cross the rotated vertical Metal3 PG pin shapes.
add_pdn_stripe \
    -grid sram_grid_vertical_pins \
    -layer "$::env(PDN_HORIZONTAL_LAYER)" \
    -width "$::env(PDN_HWIDTH)" \
    -pitch "$::env(PDN_HPITCH)" \
    -offset "$::env(PDN_HOFFSET)"

add_pdn_connect \
    -grid sram_grid_vertical_pins \
    -layers "Metal3_PIN_hor $::env(PDN_HORIZONTAL_LAYER)"

# Preserve the live OpenDB/DEF if pdngen aborts, for the always-run layout renderer.
source [file normalize [file join [file dirname [info script]] ../.github/scripts/pdn_debug_capture.tcl]]
