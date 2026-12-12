`default_nettype none
`timescale 1ns / 1ps

module tb ();

  initial begin
    $dumpfile("tb.fst");
    $dumpvars(0, tb);
    #1;
  end

  reg clk;
  reg rst_n;
  reg ena;
  reg [7:0] ui_in;
  wire [7:0] uio_in;
  wire [7:0] memory_data;
  wire [7:0] memory_oe;
  wire [7:0] uo_out;
  wire [7:0] uio_out;
  wire [7:0] uio_oe;
  wire [15:0] memory_request_count;
  wire [15:0] memory_request_addr0;
  wire [15:0] memory_request_addr1;

  // The host drives the shared bus only during the three data-byte cycles.
  assign uio_in = (|memory_oe) ? memory_data : 8'h00;

  SerialMemorySlaveIf memory_host (
      .clk(clk),
      .rst(~rst_n),
      .dsi(uio_out),
      .doe(memory_oe),
      .dso(memory_data),
      .request_count(memory_request_count),
      .request_addr0(memory_request_addr0),
      .request_addr1(memory_request_addr1)
  );

`ifdef GL_TEST
  wire VPWR = 1'b1;
  wire VGND = 1'b0;
`endif

  tt_um_opi_siliconpudx user_project (
`ifdef GL_TEST
      .VPWR(VPWR),
      .VGND(VGND),
`endif
      .ui_in  (ui_in),
      .uo_out (uo_out),
      .uio_in (uio_in),
      .uio_out(uio_out),
      .uio_oe (uio_oe),
      .ena    (ena),
      .clk    (clk),
      .rst_n  (rst_n)
  );

endmodule
