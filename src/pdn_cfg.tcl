# GF180 SRAM-aware PDN configuration.
source $::env(SCRIPTS_DIR)/openroad/common/pdn_cfg.tcl

define_pdn_grid \
    -macro \
    -instances { \
        sram.esram_a.dp.sram \
        sram.esram_b.dp.sram \
        sram.esram_c.dp.sram \
        sram.esram_d.dp.sram \
        } \
    -name sram_grid \
    -starts_with POWER \
    -grid_over_pg_pins \
    -halo "$::env(PDN_HORIZONTAL_HALO) $::env(PDN_VERTICAL_HALO)"

add_pdn_connect \
    -grid sram_grid \
    -layers "$::env(PDN_VERTICAL_LAYER) Metal3"

# Preserve the live OpenDB/DEF if pdngen aborts, for the always-run layout renderer.
source [file normalize [file join [file dirname [info script]] ../.github/scripts/pdn_debug_capture.tcl]]
