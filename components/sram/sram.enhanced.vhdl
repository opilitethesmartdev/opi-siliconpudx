----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	GF180MCU Dualport SRAM macro wrapper
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity esram is
    generic (
        IS_DP : boolean := true
    );
    port (
        clk: in std_ulogic;

        wren0 : in std_ulogic;
        addr0 : in unsigned(6 downto 0);
        di0 : in  std_ulogic_vector(7 downto 0);
        do0 : out std_ulogic_vector(7 downto 0);

        wren1 : in std_ulogic;
        addr1 : in unsigned(6 downto 0);
        di1 : in  std_ulogic_vector(7 downto 0);
        do1 : out std_ulogic_vector(7 downto 0)        
    );
end entity esram;

architecture macro of esram is
    signal a1   :  std_ulogic_vector(6 downto 0);
    signal a2   :  std_ulogic_vector(6 downto 0);
    signal d1   :  std_ulogic_vector(7 downto 0);
    signal d2   :  std_ulogic_vector(7 downto 0);
    signal we1  :  std_ulogic;
    signal we2  :  std_ulogic;
    signal clk1 :  std_ulogic;
    signal clk2 :  std_ulogic;
    signal q1   :  std_ulogic_vector(7 downto 0);
    signal q2   :  std_ulogic_vector(7 downto 0);
    signal vdd  :  std_ulogic;
    signal vss  :  std_ulogic;

    component DP8TRBlock_128x8 is
        port(
            a1   : in std_ulogic_vector(6 downto 0);
            a2   : in std_ulogic_vector(6 downto 0);
            d1   : in std_ulogic_vector(7 downto 0);
            d2   : in std_ulogic_vector(7 downto 0);
            we1  : in std_ulogic;
            we2  : in std_ulogic;
            clk1 : in std_ulogic;
            clk2 : in std_ulogic;
            q1  : out std_ulogic_vector(7 downto 0);
            q2  : out std_ulogic_vector(7 downto 0);
            vdd : in std_ulogic;
            vss : in std_ulogic
        );
    end component;

    component SP6TRBlock_128x8 is
        port(
            a   : in std_ulogic_vector(6 downto 0);
            d   : in std_ulogic_vector(7 downto 0);
            we  : in std_ulogic;
            clk : in std_ulogic;
            q  : out std_ulogic_vector(7 downto 0)
        );
    end component;
begin
    -- Synthesis placeholders only: LibreLane rebinds these macro PG pins to VPWR/VGND.
    vdd <= '1';
    vss <= '0';

    dp : if IS_DP = true generate
        sram : DP8TRBlock_128x8
            port map(
                a1   => a1,
                a2   => a2,
                d1   => d1,
                d2   => d2,
                we1  => we1,
                we2  => we2,
                clk1 => clk1,
                clk2 => clk2,
                q1   => q1,
                q2   => q2,
                vdd  => vdd,
                vss  => vss
        );
    end generate dp;

    sp : if IS_DP = false generate
        sram : SP6TRBlock_128x8
            port map(
                a   => a1,
                d   => d1,
                we  => we1,
                clk => clk1,
                q   => q1
        );
    end generate sp;

    clk1 <= clk;
    we1  <= wren0;
    a1 <= std_ulogic_vector(addr0);
    d1 <= di0;
    do0 <= q1;
    
    clk2 <= clk;
    we2  <= wren1;
    a2 <= std_ulogic_vector(addr1);
    d2 <= di1;
    do1 <= q2;
    
end architecture macro;