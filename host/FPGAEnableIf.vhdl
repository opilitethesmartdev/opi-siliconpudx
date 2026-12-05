----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	FPGA Enable button interface
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity FPGAEnableIf is
    port (
        clk : in std_ulogic;
        rst_i : in std_ulogic;
        ena_i : in std_ulogic;

        rst : out std_ulogic;
        ena : out std_ulogic
        
    );
end entity FPGAEnableIf;

architecture rtl of FPGAEnableIf is
    signal rst_n, rst_ns : std_ulogic;
    signal en_n, en_ns : std_ulogic;
    signal enre : std_ulogic;
begin
    rst_n <= not rst_i;
    rst <= rst_ns;

    rstsync : entity work.rst_sync
        generic map(
            POL => "ah"
        )
        port map(
            clk => clk,
            ri  => rst_n,
            ro  => rst_ns
    );
    
    en_n <= not ena_i;
    ensync : entity work.sync2
        port map(
            clk => clk,
            rst => rst_ns,
            i   => en_n,
            o   => en_ns
    );

    enedge : entity work.edgendr
        generic map(
            polarity => "rising"
        )
        port map(
            clk => clk,
            rst => rst_ns,
            i   => en_ns,
            o   => enre
    );


    enff : entity work.t_ffr
        port map(
            clk => clk,
            rst => rst_ns,
            i   => enre,
            o   => ena
    );
    
    
end architecture rtl;