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
        ui_in   : in  std_ulogic_vector(7 downto 1); -- ui_in(0) is for common mux
        uo_out  : out std_ulogic_vector(7 downto 0);
        uio_in  : in  std_ulogic_vector(7 downto 0);
        uio_out : out std_ulogic_vector(7 downto 0);
        uio_oe  : out std_ulogic_vector(7 downto 0);

        -- T3 Interface
        t3_x : out std_ulogic_vector(7 downto 0);
        t3_a : out std_ulogic_vector(7 downto 0);
        t3_b : out std_ulogic_vector(7 downto 0);
        t3_q : in  std_ulogic_vector(7 downto 0);
        t3ps : in  std_ulogic;
        t3pm : out std_ulogic
    );
end entity t3_harness;

architecture rtl of t3_harness is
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

    signal t3_mx  :  std_ulogic_vector(WORDWIDTH-1 downto 0);
    signal t3_ma  :  std_ulogic_vector(WORDWIDTH-1 downto 0);
    signal t3_mb  :  std_ulogic_vector(WORDWIDTH-1 downto 0);
    signal t3_mp  :  std_ulogic;
    signal t3_mq  :  std_ulogic_vector(WORDWIDTH-1 downto 0);
    signal t3_mu  :  std_ulogic;

    

begin

    asic : entity work.asic_harness
        port map(
            clk     => clk,
            rst     => rst,
            en      => en,
            o       => o,
            ten     => ten,
            doe     => doe,
            dmo     => dmo,
            dmi     => dmi,
            gpsmi_o => pin_o,
            gpsmi_i => pin_i,
            rx      => rx,
            tx      => tx,
            t3_mx  => t3_mx,
            t3_ma  => t3_ma,
            t3_mb  => t3_mb,
            t3_mp  => t3_mp,
            t3_mq  => t3_mq,
            t3_mu  => t3_mu
    );

    t3if : entity work.T3HandshakeIf
        port map(
            clk => clk,
            rst => rst,
            mx  => t3_mx,
            ma  => t3_ma,
            mb  => t3_mb,
            mp  => t3_mp,
            mq  => t3_mq,
            mu  => t3_mu,
            sx  => t3_x,
            sa  => t3_a,
            sb  => t3_b,
            sq  => t3_q,
            mh  => t3pm,
            sh  => t3ps
    );


    rst <= not rst_n;

    uo_out <= '0' & tx & pin_o(3 downto 0) & o;
    rx <= ui_in(7);
    en <= ui_in(1);

    pin_i <= ui_in(6 downto 2);

    uio_out <= dmo;
    uio_oe <= doe;
    dmi <= uio_in;
end architecture rtl;
