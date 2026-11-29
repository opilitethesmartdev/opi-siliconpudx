`default_nettype none
`timescale 1ns / 1ps
module tb;
  initial begin
    $dumpfile("tb.fst");
    $dumpvars(0, tb);
    #1;
  end

  reg clk;
  reg rst_n;
  reg ena;
  reg [7:0] ui_in;
  reg [7:0] uio_in;
  wire [7:0] uo_out;
  wire [7:0] uio_out;
  wire [7:0] uio_oe;

  wire sram_cs_n;
  wire sram_we_n;
  wire [3:0] sram_wmask;
  wire [8:0] sram_addr;
  wire [31:0] sram_wdata;
  wire [31:0] sram_rdata;

`ifdef GL_TEST
  wire VDPWR = 1'b1;
  wire VAPWR = 1'b1;
  wire VGND = 1'b0;
`endif

  tt_um_opi_siliconpudx user_project (
`ifdef GL_TEST
    .VDPWR(VDPWR), .VAPWR(VAPWR), .VGND(VGND),
`endif
    .ui_in(ui_in), .uo_out(uo_out),
    .uio_in(uio_in), .uio_out(uio_out), .uio_oe(uio_oe),
    .ena(ena), .clk(clk), .rst_n(rst_n),
    .sram_cs_n(sram_cs_n), .sram_we_n(sram_we_n), .sram_wmask(sram_wmask),
    .sram_addr(sram_addr), .sram_wdata(sram_wdata), .sram_rdata(sram_rdata)
  );

  shared_sram shared_memory (
`ifdef GL_TEST
    .VDPWR(VDPWR), .VGND(VGND),
`endif
    .clk(clk), .sram_cs_n(sram_cs_n), .sram_we_n(sram_we_n),
    .sram_wmask(sram_wmask), .sram_addr(sram_addr),
    .sram_wdata(sram_wdata), .sram_rdata(sram_rdata)
  );

  // Independent instance for checking the shared SRAM's synchronous protocol.
  reg test_sram_cs_n;
  reg test_sram_we_n;
  reg [3:0] test_sram_wmask;
  reg [8:0] test_sram_addr;
  reg [31:0] test_sram_wdata;
  wire [31:0] test_sram_rdata;

  shared_sram test_memory (
`ifdef GL_TEST
    .VDPWR(VDPWR), .VGND(VGND),
`endif
    .clk(clk), .sram_cs_n(test_sram_cs_n), .sram_we_n(test_sram_we_n),
    .sram_wmask(test_sram_wmask), .sram_addr(test_sram_addr),
    .sram_wdata(test_sram_wdata), .sram_rdata(test_sram_rdata)
  );

  initial begin
    test_sram_cs_n = 1'b1;
    test_sram_we_n = 1'b1;
    test_sram_wmask = 4'b0000;
    test_sram_addr = 9'd0;
    test_sram_wdata = 32'd0;
  end
endmodule
`default_nettype wire
