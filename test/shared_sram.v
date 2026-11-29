/*
 * shared_sram.v - behavioural model of the shared SRAM front-end from
 * tt-multiplexer-sram-v2/rtl/tt_top.v.
 *
 * The mux implements a 512x32 logical memory with two 256x32 Arrakeen banks.
 * It registers chip-select, bank-select, byte write enables and write data,
 * then drives each physical SRAM bank. This reproduces the externally visible
 * SRAM timing without adding any of this memory logic to the OPI project.
 *
 * SPDX-License-Identifier: Apache-2.0
 */
`default_nettype none

module shared_sram (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        sram_cs,
    input  wire        sram_we,
    input  wire [3:0]  sram_wmask,
    input  wire [8:0]  sram_addr,
    input  wire [31:0] sram_wdata,
    output wire [31:0] sram_rdata
);

  wire [3:0] we_lo = {4{sram_cs & sram_we & ~sram_addr[8]}} & sram_wmask;
  wire [3:0] we_hi = {4{sram_cs & sram_we &  sram_addr[8]}} & sram_wmask;

  reg        bank_d, cs_d;
  reg [3:0]  we_lo_d, we_hi_d;
  reg [31:0] wdata_d;

  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      bank_d  <= 1'b0;
      cs_d    <= 1'b0;
      we_lo_d <= 4'h0;
      we_hi_d <= 4'h0;
      wdata_d <= 32'h0;
    end else begin
      bank_d  <= sram_addr[8];
      cs_d    <= sram_cs;
      we_lo_d <= we_lo;
      we_hi_d <= we_hi;
      wdata_d <= sram_wdata;
    end

  wire [31:0] q_lo, q_hi;
  assign sram_rdata = cs_d ? (bank_d ? q_hi : q_lo) : 32'h0;

  SP6TSRAM256x32 sram_lo (
    .a(sram_addr[7:0]), .d(wdata_d), .we(we_lo_d), .clk(clk), .q(q_lo)
  );
  SP6TSRAM256x32 sram_hi (
    .a(sram_addr[7:0]), .d(wdata_d), .we(we_hi_d), .clk(clk), .q(q_hi)
  );

endmodule

`default_nettype wire
