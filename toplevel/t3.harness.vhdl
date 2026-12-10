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
        ui_in   : in  std_ulogic_vector(7 downto 0); -- ui_in(0) is for common mux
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
        t3pm : out std_ulogic;

        -- SRAM Access (master)
            ms0w0 : out std_ulogic;
            ms0a0 : out unsigned(6 downto 0);
            ms0i0 : out std_ulogic_vector(7 downto 0);
            ms0o0 : in  std_ulogic_vector(7 downto 0);

            ms0w1 : out std_ulogic;
            ms0a1 : out unsigned(6 downto 0);
            ms0i1 : out std_ulogic_vector(7 downto 0);
            ms0o1 : in  std_ulogic_vector(7 downto 0);

            ms1w0 : out std_ulogic;
            ms1a0 : out unsigned(6 downto 0);
            ms1i0 : out std_ulogic_vector(7 downto 0);
            ms1o0 : in  std_ulogic_vector(7 downto 0);

            ms1w1 : out std_ulogic;
            ms1a1 : out unsigned(6 downto 0);
            ms1i1 : out std_ulogic_vector(7 downto 0);
            ms1o1 : in  std_ulogic_vector(7 downto 0);

        -- SRAM Access (secondary)
            ss0w0 : out std_ulogic;
            ss0a0 : out unsigned(6 downto 0);
            ss0i0 : out std_ulogic_vector(7 downto 0);
            ss0o0 : in  std_ulogic_vector(7 downto 0);

            ss0w1 : out std_ulogic;
            ss0a1 : out unsigned(6 downto 0);
            ss0i1 : out std_ulogic_vector(7 downto 0);
            ss0o1 : in  std_ulogic_vector(7 downto 0);

            ss1w0 : out std_ulogic;
            ss1a0 : out unsigned(6 downto 0);
            ss1i0 : out std_ulogic_vector(7 downto 0);
            ss1o0 : in  std_ulogic_vector(7 downto 0);

            ss1w1 : out std_ulogic;
            ss1a1 : out unsigned(6 downto 0);
            ss1i1 : out std_ulogic_vector(7 downto 0);
            ss1o1 : in  std_ulogic_vector(7 downto 0)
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
            t3_mu  => t3_mu,
                ms0w0  => ms0w0,
                ms0a0  => ms0a0,
                ms0i0  => ms0i0,
                ms0o0  => ms0o0,
                ms0w1  => ms0w1,
                ms0a1  => ms0a1,
                ms0i1  => ms0i1,
                ms0o1  => ms0o1,
                ms1w0  => ms1w0,
                ms1a0  => ms1a0,
                ms1i0  => ms1i0,
                ms1o0  => ms1o0,
                ms1w1  => ms1w1,
                ms1a1  => ms1a1,
                ms1i1  => ms1i1,
                ms1o1  => ms1o1,
                ss0w0  => ss0w0,
                ss0a0  => ss0a0,
                ss0i0  => ss0i0,
                ss0o0  => ss0o0,
                ss0w1  => ss0w1,
                ss0a1  => ss0a1,
                ss0i1  => ss0i1,
                ss0o1  => ss0o1,
                ss1w0  => ss1w0,
                ss1a0  => ss1a0,
                ss1i0  => ss1i0,
                ss1o0  => ss1o0,
                ss1w1  => ss1w1,
                ss1a1  => ss1a1,
                ss1i1  => ss1i1,
                ss1o1  => ss1o1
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
