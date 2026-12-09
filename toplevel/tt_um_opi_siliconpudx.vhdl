----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	ASIC IO layout interface (Tiny Tapeout wrapper)
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.sm_pkg.all;
use work.core_pkg.all;
use work.register_pkg.all;

entity tt_um_opi_siliconpudx is
    port(
        -- Tiny Tapeout standard signals
        clk     : in  std_ulogic;
        rst_n   : in  std_ulogic;
        ena     : in  std_ulogic;
        ui_in   : in  std_ulogic_vector(7 downto 0);
        uo_out  : out std_ulogic_vector(7 downto 0);
        uio_in  : in  std_ulogic_vector(7 downto 0);
        uio_out : out std_ulogic_vector(7 downto 0);
        uio_oe  : out std_ulogic_vector(7 downto 0)
    );
end entity tt_um_opi_siliconpudx;

architecture rtl of tt_um_opi_siliconpudx is
    signal rst :  std_ulogic;
    signal o   :  std_ulogic_vector(1 downto 0);
    signal en  :  std_ulogic;

    signal tx : std_ulogic;
    signal rx : std_ulogic;

    signal pin_o : std_ulogic_vector(GPSMI_WO-1 downto 0);
    signal pin_i : std_ulogic_vector(GPSMI_WI-1 downto 0);

    signal ten :  std_ulogic;
    signal doe :  std_ulogic_vector(SM_W-1 downto 0);
    signal dmo :  std_ulogic_vector(SM_W-1 downto 0);
    signal dmi :  std_ulogic_vector(SM_W-1 downto 0);
    
    signal t3_x : std_ulogic_vector(7 downto 0);
    signal t3_a : std_ulogic_vector(7 downto 0);
    signal t3_b : std_ulogic_vector(7 downto 0);
    signal t3_q : std_ulogic_vector(7 downto 0);

begin
    asic : entity work.asic_harness
        port map(
            clk     => clk,
            rst     => rst,
            en      => en,
            o       => o,
            re_cmd  => (others => '0'),
            re_addr => (others => '0'),
            re_i    => (others => '0'),
            re_o    => open,
            ten     => ten,
            doe     => doe,
            dmo     => dmo,
            dmi     => dmi,
            gpsmi_o => pin_o,
            gpsmi_i => pin_i,
            rx      => rx,
            tx      => tx,
            t3_x    => open,
            t3_a    => open,
            t3_b    => open,
            t3_q    => (others => '0'),
            t3ps    => '0',
            t3pm    => open
    );



    --i_asic_harness : entity work.asic_harness
    --    port map(
    --        clk         => clk,
    --        rst         => rst_n,
    --        en          => en,
    --        o           => o,
    --        re_cmd      => (others => '0'),
    --        re_addr     => (others => '0'),
    --        re_i        => (others => '0'),
    --        re_o        => open,
    --        ten         => ten,
    --        doe         => doe,
    --        dmo         => dmo,
    --        dmi         => dmi,
    --        pin_o       => pin_o,
    --        pin_i       => pin_i,
    --        rx          => rx,
    --        tx          => tx,
    --        t3_x       => open,
    --        t3_a       => open,
    --        t3_b       => open,
    --        t3_q       => (others => '0')
    --    );

    rst <= not rst_n;

    uo_out <= '0' & tx & pin_o(3 downto 0) & o;
    rx <= ui_in(7);
    en <= ui_in(0);

    pin_i <= ui_in(6 downto 1);

    uio_out <= dmo;
    uio_oe <= doe;
    dmi <= uio_in;
end architecture rtl;
