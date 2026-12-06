# GF180 SRAM-aware PDN configuration.
source $::env(SCRIPTS_DIR)/openroad/common/pdn_cfg.tcl

# The SRAM a2[1] macro pin is Metal3-only and only 0.28um wide.
# Keep Metal4 clear over its full length so detailed routing reaches the pin
# on Metal3 and moves any Via3 transition to a wider segment outside it.
# Macro origin is (50, 50) um; a2[1] spans (301.18..304.16, 142.61..142.89) um.
create_obstruction -region {301.06 142.41 304.28 143.09} -layer Metal4 -except_pg

# The SRAM d1[2] macro pin is also Metal3-only and only 0.28um wide.
# Keep Metal4 clear over its full length so Via3 is moved outside the pin.
# Macro origin is (50, 50) um; d1[2] spans (134.39..134.67, 50.00..59.14) um.
create_obstruction -region {134.27 49.80 134.79 59.40} -layer Metal4 -except_pg

define_pdn_grid \
    -macro \
    -instances { \
        i_asic_harness.i_toplevel.regb.sram.dp_sram \
        } \
    -name sram_grid \
    -starts_with POWER \
    -grid_over_pg_pins \
    -halo "$::env(PDN_HORIZONTAL_HALO) $::env(PDN_VERTICAL_HALO)"

add_pdn_connect \
    -grid sram_grid \
    -layers "$::env(PDN_VERTICAL_LAYER) Metal3"
