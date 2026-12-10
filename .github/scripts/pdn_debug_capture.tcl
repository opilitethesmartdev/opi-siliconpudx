# Capture the live OpenDB state if PDN generation aborts.
# This is intentionally a wrapper around pdngen: the original command and
# its error are preserved, but the database is written before the error exits
# the OpenROAD stage.

if {[llength [info commands pdngen]] == 1} {
    rename pdngen __opi_original_pdngen

    proc pdngen {args} {
        set status [catch {__opi_original_pdngen {*}$args} result options]

        if {$status != 0} {
            set stem [file normalize [file join [pwd] pdn_debug_failure]]
            if {[catch {write_db "${stem}.odb"} save_error]} {
                puts stderr "OPI_PDN_DEBUG: failed to save ODB checkpoint: $save_error"
            } else {
                puts "OPI_PDN_DEBUG: saved ODB checkpoint to ${stem}.odb"
            }
            if {[catch {write_def "${stem}.def"} save_error]} {
                puts stderr "OPI_PDN_DEBUG: failed to save DEF checkpoint: $save_error"
            } else {
                puts "OPI_PDN_DEBUG: saved DEF checkpoint to ${stem}.def"
            }
        }

        if {$status != 0} {
            return -options $options $result
        }
        return $result
    }
} else {
    puts stderr "OPI_PDN_DEBUG: pdngen command unavailable; cannot install failure checkpoint hook"
}
