/*
 * Local simulation wrapper for the shared SRAM macro used by tt-multiplexer-common-sram.
 * The actual 512x32 macro is instantiated by the shared multiplexer, not by this project.
 *
 * SPDX-License-Identifier: Apache-2.0
 */
`default_nettype none

module shared_sram (
`ifdef USE_POWER_PINS
    input  wire        VDPWR,
    input  wire        VGND,
`endif
    input  wire        clk,
    input  wire        sram_cs_n,
    input  wire        sram_we_n,
    input  wire [3:0]  sram_wmask,
    input  wire [8:0]  sram_addr,
    input  wire [31:0] sram_wdata,
    output wire [31:0] sram_rdata
);

    c4m_arrakeen_sram_512x32 sram (
`ifdef USE_POWER_PINS
        .VDPWR (VDPWR),
        .VGND  (VGND),
`endif
        .clk   (clk),
        .cs_n  (sram_cs_n),
        .we_n  (sram_we_n),
        .wmask (sram_wmask),
        .addr  (sram_addr),
        .din   (sram_wdata),
        .dout  (sram_rdata)
    );

endmodule

`default_nettype wire
