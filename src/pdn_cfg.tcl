# GF180 SRAM-aware PDN configuration.
source $::env(SCRIPTS_DIR)/openroad/common/pdn_cfg.tcl

# Targeted GF180 SRAM write-data driver sizing.
# Sourced by OpenROAD during GeneratePDN, after read_current_odb has loaded
# the PnR Liberty libraries and OpenDB design.
set sram_write_data_resize_targets {
    _1693_
    _1702_
    _1713_
}
foreach inst_name $sram_write_data_resize_targets {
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
    puts "\[INFO\] SRAM write-data resize: $inst_name $current_master -> gf180mcu_fd_sc_mcu7t5v0__nor2_2"
}


# Targeted SRAM address driver sizing. These OAI211_1 cells drive
# the slower address inputs of the dual-port SRAM macro.
set sram_address_resize_targets {
    _1747_
    _1750_
    _1756_
    _1759_
}
foreach inst_name $sram_address_resize_targets {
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
    puts "\[INFO\] SRAM address resize: $inst_name $current_master -> gf180mcu_fd_sc_mcu7t5v0__oai211_2"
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
