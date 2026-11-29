// SPDX-License-Identifier: Apache-2.0
// Physical wrapper. All processor and ASIC VHDL source files remain unchanged.

`default_nettype none
module tt_um_opi_siliconpudx (
    input wire clk, input wire rst_n, input wire ena,
    input wire [7:0] ui_in, output wire [7:0] uo_out,
    input wire [7:0] uio_in, output wire [7:0] uio_out, output wire [7:0] uio_oe,

    output wire sram_cs,
    output wire sram_we,
    output wire [3:0] sram_wmask,
    output wire [8:0] sram_addr,
    output wire [31:0] sram_wdata,
    input wire [31:0] sram_rdata
);
    wire rst = ~rst_n;
    wire [1:0] core_en = {1'b0, ena};
    wire [1:0] status;
    wire mosi, t_si, instruction;
    wire ram_en, ram_wren;
    wire [31:0] ram_mask, ram_din;
    wire [8:0] ram_addr;

    // Keep the original instance name so macro_placement.cfg remains valid.
    asic_harness i_asic_harness (
        .clk(clk), .rst(rst), .en(core_en), .o(status),
        .mosi(mosi), .t_si(t_si), .miso(ui_in[7]), .t_so(ui_in[6]),
        .ram_en(ram_en), .ram_wren(ram_wren), .ram_mask(ram_mask),
        .ram_addr(ram_addr), .ram_din(ram_din), .ram_dout(sram_rdata),
        .instruction(instruction)
    );

    assign sram_cs = ram_en;
    assign sram_we = ram_wren;
    assign sram_addr = ram_addr;
    assign sram_wdata = ram_din;

    // Convert the VHDL 32-bit bit-mask to the shared SRAM's four byte enables.
    assign sram_wmask[0] = |ram_mask[7:0];
    assign sram_wmask[1] = |ram_mask[15:8];
    assign sram_wmask[2] = |ram_mask[23:16];
    assign sram_wmask[3] = |ram_mask[31:24];

    // Retain a five-cycle debug path for the instruction marker on uo_out[7].
    reg [5:0] instruction_debug_delay;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            instruction_debug_delay <= 6'b0;
        else
            instruction_debug_delay <= {instruction_debug_delay[4:0], instruction};
    end

    assign uo_out = {instruction_debug_delay[5], mosi, t_si, 3'b000, status};
    assign uio_out = 8'b0;
    assign uio_oe = 8'b0;
    wire _unused = ^uio_in;
endmodule
`default_nettype wire
