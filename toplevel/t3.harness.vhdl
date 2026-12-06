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

entity t3_harness is
    port(
        -- Tiny Tapeout standard signals
        clk     : in  std_ulogic;
        rst_n   : in  std_ulogic;
        ena     : in  std_ulogic;
        ui_in   : in  std_ulogic_vector(7 downto 0);
        uo_out  : out std_ulogic_vector(7 downto 0);
        uio_in  : in  std_ulogic_vector(7 downto 0);
        uio_out : out std_ulogic_vector(7 downto 0);
        uio_oe  : out std_ulogic_vector(7 downto 0);

        -- Internal mux
        imux_sel : in std_ulogic;

        -- Register bank external access
        re_cmd  : in std_ulogic_vector(1 downto 0);
        re_addr : in unsigned(WORDWIDTH-1 downto 0);
        re_i : in  std_ulogic_vector(WORDWIDTH-1 downto 0);
        re_o : out std_ulogic_vector(WORDWIDTH-1 downto 0);

        -- T3 Interface
        t3_x : out std_ulogic_vector(7 downto 0);
        t3_a : out std_ulogic_vector(7 downto 0);
        t3_b : out std_ulogic_vector(7 downto 0);
        t3_q : in  std_ulogic_vector(7 downto 0)
    );
end entity t3_harness;

architecture rtl of t3_harness is
    signal rst :  std_ulogic;
    signal o   :  std_ulogic_vector(1 downto 0);
    signal en  :  std_ulogic_vector(1 downto 0);

    signal tx : std_ulogic;
    signal rx : std_ulogic;

    signal pin_o : std_ulogic_vector(MM_PINO_W-1 downto 0);
    signal pin_i : std_ulogic_vector(MM_PINI_W-1 downto 0);

    signal ten :  std_ulogic;
    signal doe :  std_ulogic_vector(SM_W-1 downto 0);
    signal dmo :  std_ulogic_vector(SM_W-1 downto 0);
    signal dmi :  std_ulogic_vector(SM_W-1 downto 0);

begin

    i_asic_harness : entity work.asic_harness
        port map(
            clk         => clk,
            rst         => rst_n,
            en          => en,
            o           => o,
            re_cmd      => re_cmd,
            re_addr     => re_addr,
            re_i        => re_i,
            re_o        => re_o,
            ten         => ten,
            doe         => doe,
            dmo         => dmo,
            dmi         => dmi,
            pin_o       => pin_o,
            pin_i       => pin_i,
            rx          => rx,
            tx          => tx,
            t3_x        => t3_x,
            t3_a        => t3_a,
            t3_b        => t3_b,
            t3_q        => t3_q
        );
    rst <= not rst_n;

    uo_out <= '0' & tx & pin_o(3 downto 0) & o;
    rx <= ui_in(7);
    en <= imux_sel & ena;

    pin_i <= ui_in(6 downto 1);

    uio_out <= dmo;
    uio_oe <= doe;
    dmi <= uio_in;
end architecture rtl;
