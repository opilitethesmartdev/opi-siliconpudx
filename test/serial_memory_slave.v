// Gate-level test model of host/memoryif/SerialMemorySlaveIf.vhdl.
//
// The GL test uses Icarus Verilog, so the host-side VHDL slave cannot be
// instantiated directly. This is a cycle-equivalent Verilog translation of
// its RES/IDL/A0/A1/P/D0/D1/D2 state machine, connected to a tiny ROM.
//
// The ROM program:
//   0: wrr 0xC8, 0xA5  -- write 0xA5 to GPSMI output 0
//   2: stp              -- stop after the write
//
// The host drives the shared uio bus only during D0-D2. Address capture and
// instruction bytes use the same low-byte-first protocol as the VHDL host.
module SerialMemorySlaveIf (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] master_oe,
    input  wire [7:0] dsi,
    output reg  [7:0] doe,
    output reg  [7:0] dso,
    output reg  [15:0] request_count,
    output reg  [15:0] request_addr0,
    output reg  [15:0] request_addr1
);
    localparam RES = 3'd0, IDL = 3'd1, A0 = 3'd2, A1 = 3'd3,
               P   = 3'd4, D0  = 3'd5, D1 = 3'd6, D2 = 3'd7;

    reg [2:0] state, next_state;
    reg [15:0] a, aff;
    reg [23:0] d, dff;
    reg [23:0] rom [0:65535];

    reg req_en;
    reg [15:0] req_ad;
    reg req_ack;
    reg [23:0] req_ins;
    reg req_en_d;

    integer i;

    always @* begin
        next_state = state;
        a = aff;
        d = dff;
        doe = 8'h00;
        dso = 8'h00;
        req_en = 1'b0;
        req_ad = 16'h0000;

        case (state)
            RES: begin
                a = 16'h0000;
                d = 24'h000000;
                next_state = IDL;
            end
            // The TT wrapper does not export the host VHDL 'ten' signal.
            // Its address phase is observable as master_oe=8'hFF, so capture
            // the first address byte on that start indication (IDL/A0 merged).
            IDL: begin
                if (master_oe == 8'hFF) begin
                    a[7:0] = dsi;
                    next_state = A1;
                end
            end
            A0: begin
                a[7:0] = dsi;
                next_state = A1;
            end
            A1: begin
                a[15:8] = dsi;
                req_en = 1'b1;
                req_ad = {dsi, a[7:0]};
                next_state = P;
            end
            P: begin
                req_en = 1'b1;
                req_ad = aff;
                next_state = D0;
            end
            D0: begin
                doe = 8'hFF;
                d = req_ack ? req_ins : 24'h0A0000;
                dso = d[7:0];
                next_state = D1;
            end
            D1: begin
                doe = 8'hFF;
                dso = dff[15:8];
                next_state = D2;
            end
            D2: begin
                doe = 8'hFF;
                dso = dff[23:16];
                next_state = RES;
            end
            default: next_state = RES;
        endcase
    end

    always @(posedge clk) begin
        if (rst) begin
            state <= RES;
            aff <= 16'h0000;
            dff <= 24'h000000;
            req_ack <= 1'b0;
            req_ins <= 24'h000000;
            req_en_d <= 1'b0;
            request_count <= 16'h0000;
            request_addr0 <= 16'hFFFF;
            request_addr1 <= 16'hFFFF;
        end else begin
            state <= next_state;
            aff <= a;
            dff <= d;
            req_ack <= req_en;
            req_en_d <= req_en;

            // Model the one-cycle host memory response and count each
            // request edge, not both adjacent A1/P cycles.
            if (req_en) begin
                req_ins <= rom[req_ad];
                if (!req_en_d) begin
                    if (request_count == 0)
                        request_addr0 <= req_ad;
                    else if (request_count == 1)
                        request_addr1 <= req_ad;
                    request_count <= request_count + 1'b1;
                end
            end
        end
    end

    initial begin
        for (i = 0; i < 65536; i = i + 1)
            rom[i] = 24'h010000; // nop
        rom[16'h0000] = 24'h07C8A5; // wrr 0xC8, 0xA5
        rom[16'h0002] = 24'h060000; // stp
    end
endmodule
