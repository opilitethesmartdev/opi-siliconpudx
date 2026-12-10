----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	FPGA Toplevel
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.sm_pkg.all;
use work.uart_pkg.all;
use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity fpga_top is
    port (
        clk : in std_ulogic;
        rst : in std_ulogic;
        en  : in std_ulogic;
        sl  : in std_ulogic;

        -- UART
        rx : in  std_ulogic;
        tx : out std_ulogic;

        -- LEDS
        leds : out std_ulogic_vector(5 downto 0);

        -- IOs
        gpsmi_o : out std_ulogic_vector(GPSMI_W-2 downto 0);
        gpsmi_i : in  std_ulogic_vector(GPSMI_W-1 downto 0)

    );
end entity fpga_top;

architecture rtl of fpga_top is
    signal rst_s :  std_ulogic;
    signal ena_s :  std_ulogic;
    signal sln, sel_s :  std_ulogic;

    signal ten :  std_ulogic;
    signal dmo :  std_ulogic_vector(SM_W-1 downto 0);
    signal moe :  std_ulogic_vector(SM_W-1 downto 0);
    signal soe :  std_ulogic_vector(SM_W-1 downto 0);
    signal dmi :  std_ulogic_vector(SM_W-1 downto 0);

    signal rx0 :  std_ulogic;
    signal tx0 :  std_ulogic;
    signal rx1 :  std_ulogic;
    signal tx1 :  std_ulogic;

    signal o : std_ulogic;
    signal pin_o   :  std_ulogic_vector(3 downto 0);

    
begin
    -- Signal primitives
        controlsif : entity work.FPGAControlsIf
            port map(
                clk   => clk,
                rst_i => rst,
                ena_i => en,
                rst   => rst_s,
                ena   => ena_s
        );

        slsync : entity work.sync2
            port map(
                clk => clk,
                rst => rst_s,
                i   => sln,
                o   => sel_s
        ); sln <= not sl;
    

    -- Main Entities
        host : entity work.fpga_host
            port map(
                clk => clk,
                rst => rst_s,
                en  => sel_s,
                ten => ten,
                dmo => dmo,
                doe => soe,
                dmi => dmi,
                rx  => rx0,
                tx  => tx0
            );

        harness : entity work.fpga_harness
            port map(
                clk     => clk,
                rst     => rst,
                en      => ena_s,
                o       => o,
                ten     => ten,
                doe     => moe,
                dmo     => dmo,
                dmi     => dmi,
                rx      => rx1,
                tx      => tx1,
                pin_o   => pin_o,
                pin_i   => (others => '0'),
                gpsmi_o => gpsmi_o,
                gpsmi_i => gpsmi_i
            );
            
    -- UART Mux
        mux : entity work.UartMuxIf
            port map(
                sel  => sel_s,
                rx   => rx,
                tx   => tx,
                rx_0 => rx0,
                tx_0 => tx0,
                rx_1 => rx1,
                tx_1 => tx1
        );
    
    leds <= not(ena_s & sel_s & rst_s & pin_o(2 downto 0));
    
end architecture rtl;