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
    signal rst, rst_s :  std_ulogic;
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

    signal ms0w0   :  std_ulogic;
    signal ms0a0   :  unsigned(6 downto 0);
    signal ms0i0   :  std_ulogic_vector(7 downto 0);
    signal ms0o0   :  std_ulogic_vector(7 downto 0);
    signal ms0w1   :  std_ulogic;
    signal ms0a1   :  unsigned(6 downto 0);
    signal ms0i1   :  std_ulogic_vector(7 downto 0);
    signal ms0o1   :  std_ulogic_vector(7 downto 0);
    signal ms1w0   :  std_ulogic;
    signal ms1a0   :  unsigned(6 downto 0);
    signal ms1i0   :  std_ulogic_vector(7 downto 0);
    signal ms1o0   :  std_ulogic_vector(7 downto 0);
    signal ms1w1   :  std_ulogic;
    signal ms1a1   :  unsigned(6 downto 0);
    signal ms1i1   :  std_ulogic_vector(7 downto 0);
    signal ms1o1   :  std_ulogic_vector(7 downto 0);
    signal ss0w0   :  std_ulogic;
    signal ss0a0   :  unsigned(6 downto 0);
    signal ss0i0   :  std_ulogic_vector(7 downto 0);
    signal ss0o0   :  std_ulogic_vector(7 downto 0);
    signal ss0w1   :  std_ulogic;
    signal ss0a1   :  unsigned(6 downto 0);
    signal ss0i1   :  std_ulogic_vector(7 downto 0);
    signal ss0o1   :  std_ulogic_vector(7 downto 0);
    signal ss1w0   :  std_ulogic;
    signal ss1a0   :  unsigned(6 downto 0);
    signal ss1i0   :  std_ulogic_vector(7 downto 0);
    signal ss1o0   :  std_ulogic_vector(7 downto 0);
    signal ss1w1   :  std_ulogic;
    signal ss1a1   :  unsigned(6 downto 0);
    signal ss1i1   :  std_ulogic_vector(7 downto 0);
    signal ss1o1   :  std_ulogic_vector(7 downto 0);
    

begin
    rst_sync : entity work.rst_sync
        generic map(
            POL => "ah"
        )
        port map(
            clk => clk,
            ri  => rst,
            ro  => rst_s
        );


    sram : entity work.SramBank
        port map(
            clk  => clk,
            saw0 => ms0w0,
            saa0 => ms0a0,
            sai0 => ms0i0,
            sao0 => ms0o0,
            saw1 => ms0w1,
            saa1 => ms0a1,
            sai1 => ms0i1,
            sao1 => ms0o1,
            sbw0 => ms1w0,
            sba0 => ms1a0,
            sbi0 => ms1i0,
            sbo0 => ms1o0,
            sbw1 => ms1w1,
            sba1 => ms1a1,
            sbi1 => ms1i1,
            sbo1 => ms1o1,
            scw0 => ss0w0,
            sca0 => ss0a0,
            sci0 => ss0i0,
            sco0 => ss0o0,
            scw1 => ss0w1,
            sca1 => ss0a1,
            sci1 => ss0i1,
            sco1 => ss0o1,
            sdw0 => ss1w0,
            sda0 => ss1a0,
            sdi0 => ss1i0,
            sdo0 => ss1o0,
            sdw1 => ss1w1,
            sda1 => ss1a1,
            sdi1 => ss1i1,
            sdo1 => ss1o1
        );


    asic : entity work.asic_harness
        port map(
            clk     => clk,
            rst     => rst_s,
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
            t3_mx  => open,
            t3_ma  => open,
            t3_mb  => open,
            t3_mp  => open,
            t3_mq  => (others => '0'),
            t3_mu  => '0',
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

    rst <= not rst_n;

    uo_out <= tx & pin_o(5 downto 0) & (or o);
    rx <= ui_in(7);
    en <= ui_in(0);

    pin_i <= ui_in(5 downto 1);

    uio_out <= dmo;
    uio_oe <= doe;
    dmi <= uio_in;
end architecture rtl;
