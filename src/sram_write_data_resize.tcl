# Target the three NOR2_1 gates feeding SRAM write-data ECO buffers.
# LibreLane also sources this file in OpenSTA corner setup, where size_cell
# is unavailable. Apply the ECO only when running under OpenROAD.
if {[llength [info commands size_cell]] > 0} {
    puts "Applying targeted SRAM write-data driver sizing"
    size_cell _1693_ gf180mcu_fd_sc_mcu7t5v0__nor2_2
    size_cell _1702_ gf180mcu_fd_sc_mcu7t5v0__nor2_2
    size_cell _1713_ gf180mcu_fd_sc_mcu7t5v0__nor2_2
} else {
    puts "Skipping SRAM write-data sizing in OpenSTA context"
}
