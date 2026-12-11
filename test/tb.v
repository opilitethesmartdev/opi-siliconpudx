`default_nettype none
`timescale 1ns / 1ps

/* This testbench just instantiates the module and makes some convenient wires
   that can be driven / tested by the cocotb test.py.
*/
module tb ();

  // Dump the signals to a FST file. You can view it with gtkwave or surfer.
  initial begin
    $dumpfile("tb.fst");
    $dumpvars(0, tb);
    #1;
  end

  // Wire up the inputs and outputs:
  reg clk;
  reg rst_n;
  reg ena;
  reg [7:0] ui_in;
  wire [7:0] uio_in;
  wire [7:0] memory_data;
  wire [7:0] memory_oe;
  wire [15:0] memory_request_count;
  wire [15:0] memory_request_addr0;
  wire [15:0] memory_request_addr1;

  // The host ROM drives the shared bus only during the three data-byte cycles.
  assign uio_in = (|memory_oe) ? memory_data : 8'h00;

  SerialMemorySlaveIf memory_host (
      .clk(clk),
      .rst(~rst_n),
      .master_oe(uio_oe),
      .dsi(uio_out),
      .doe(memory_oe),
      .dso(memory_data),
      .request_count(memory_request_count),
      .request_addr0(memory_request_addr0),
      .request_addr1(memory_request_addr1)
  );
  wire [7:0] uo_out;
  wire [7:0] uio_out;
  wire [7:0] uio_oe;
`ifdef GL_TEST
  wire VPWR = 1'b1;
  wire VGND = 1'b0;
`endif

  // Replace tt_um_example with your module name:
  tt_um_opi_siliconpudx user_project (

      // Include power ports for the Gate Level test:
`ifdef GL_TEST
      .VPWR(VPWR),
      .VGND(VGND),
`endif

      .ui_in  (ui_in),    // Dedicated inputs
      .uo_out (uo_out),   // Dedicated outputs
      .uio_in (uio_in),   // IOs: Input path
      .uio_out(uio_out),  // IOs: Output path
      .uio_oe (uio_oe),   // IOs: Enable path (active high: 0=input, 1=output)
      .ena    (ena),      // enable - goes high when design is selected
      .clk    (clk),      // clock
      .rst_n  (rst_n)     // not reset
  );

endmodule
