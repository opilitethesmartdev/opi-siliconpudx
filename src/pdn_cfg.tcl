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


# The remaining worst max-slew violations are SRAM address drivers.
# Replace only the cells identified in the post-route STA report, after
# verifying their synthesized masters so a netlist change cannot silently
# resize an unrelated instance.
set sram_addr_oai211_targets {
    _2768_
    _2771_
    _2774_
    _2777_
}
foreach inst_name $sram_addr_oai211_targets {
    set inst [sta::find_instance $inst_name]
    if {$inst eq "NULL"} {
        error "SRAM address resize: instance '$inst_name' was not found"
    }
    set current_cell [$inst liberty_cell]
    if {$current_cell eq "NULL"} {
        error "SRAM address resize: '$inst_name' has no Liberty cell"
    }
    set current_master [sta::get_name $current_cell]
    if {$current_master ne "gf180mcu_fd_sc_mcu7t5v0__oai211_1"} {
        error "SRAM address resize: '$inst_name' expected oai211_1, found '$current_master'"
    }
    if {![sta::replace_cell $inst gf180mcu_fd_sc_mcu7t5v0__oai211_2]} {
        error "SRAM address resize: replacement failed for '$inst_name'"
    }
    puts "SRAM address resize: $inst_name $current_master -> gf180mcu_fd_sc_mcu7t5v0__oai211_2"
}

set sram_addr_oai22_targets {
    _2787_
    _2789_
    _2790_
    _2791_
    _2792_
    _2793_
}
foreach inst_name $sram_addr_oai22_targets {
    set inst [sta::find_instance $inst_name]
    if {$inst eq "NULL"} {
        error "SRAM address resize: instance '$inst_name' was not found"
    }
    set current_cell [$inst liberty_cell]
    if {$current_cell eq "NULL"} {
        error "SRAM address resize: '$inst_name' has no Liberty cell"
    }
    set current_master [sta::get_name $current_cell]
    if {$current_master ne "gf180mcu_fd_sc_mcu7t5v0__oai22_1"} {
        error "SRAM address resize: '$inst_name' expected oai22_1, found '$current_master'"
    }
    if {![sta::replace_cell $inst gf180mcu_fd_sc_mcu7t5v0__oai22_2]} {
        error "SRAM address resize: replacement failed for '$inst_name'"
    }
    puts "SRAM address resize: $inst_name $current_master -> gf180mcu_fd_sc_mcu7t5v0__oai22_2"
}

# The worst remaining write-data slew violations are the NOR2_1
# drivers feeding the ECO buffers on SRAM data bits 1, 2, and 4.
# Upsize only these source drivers; keep the buffer cells and placements
# unchanged so the effect on the long driver-to-buffer routes is isolated.
set sram_data_nor2_targets {
    _2735_
    _2686_
    _2690_
}
foreach inst_name $sram_data_nor2_targets {
    set inst [sta::find_instance $inst_name]
    if {$inst eq "NULL"} {
        error "SRAM write-data resize: instance '$inst_name' was not found"
    }
    set current_cell [$inst liberty_cell]
    if {$current_cell eq "NULL"} {
        error "SRAM write-data resize: '$inst_name' has no Liberty cell"
    }
    set current_master [sta::get_name $current_cell]
    if {$current_master ne "gf180mcu_fd_sc_mcu7t5v0__nor2_1"} {
        error "SRAM write-data resize: '$inst_name' expected nor2_1, found '$current_master'"
    }
    if {![sta::replace_cell $inst gf180mcu_fd_sc_mcu7t5v0__nor2_2]} {
        error "SRAM write-data resize: replacement failed for '$inst_name'"
    }
    puts "SRAM write-data resize: $inst_name $current_master -> gf180mcu_fd_sc_mcu7t5v0__nor2_2"
}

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
