# GF180 SRAM-aware PDN configuration.
source $::env(SCRIPTS_DIR)/openroad/common/pdn_cfg.tcl

# The SRAM D1[0] macro pin is Metal3-only and only 0.28um wide.
# A Via3 landing directly on that pin has zero horizontal Metal3 enclosure.
# Keep Metal4 clear around the pin so detailed routing connects to the macro
# on Metal3 and places the M3-M4 transition on a wider segment outside it.
# Macro placement is fixed at (50, 50) um, and D1[0] is at
# (89.27..89.55, 50.00..59.14) um in the macro LEF. The obstruction spans
# the complete pin length so no Via3 can land anywhere on the narrow M3 shape.
create_obstruction -region {89.15 49.80 89.67 59.40} -layer Metal4 -except_pg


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




# Increase drive on the heavily loaded instruction/register output flops.
# DFFRNQ_2 has the same clock input capacitance as DFFRNQ_1, with a stronger
# Q output. The targets are checked against the synthesized cell before swap.
set high_fanout_flop_targets {
    _2080_
    _2090_
    _2091_
    _2092_
    _2095_
    _2100_
    _2103_
}
foreach inst_name $high_fanout_flop_targets {
    set inst [sta::find_instance $inst_name]
    if {$inst eq "NULL"} {
        error "High-fanout flop resize: instance '$inst_name' was not found"
    }

    set current_cell [$inst liberty_cell]
    if {$current_cell eq "NULL"} {
        error "High-fanout flop resize: '$inst_name' has no Liberty cell"
    }
    set current_master [sta::get_name $current_cell]
    if {$current_master ne "gf180mcu_fd_sc_mcu7t5v0__dffrnq_1"} {
        error "High-fanout flop resize: '$inst_name' expected dffrnq_1, found '$current_master'"
    }

    if {![sta::replace_cell $inst gf180mcu_fd_sc_mcu7t5v0__dffrnq_2]} {
        error "High-fanout flop resize: replacement failed for '$inst_name'"
    }
    puts "\[INFO\] High-fanout flop resize: $inst_name $current_master -> gf180mcu_fd_sc_mcu7t5v0__dffrnq_2"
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
