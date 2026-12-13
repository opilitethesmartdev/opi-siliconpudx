----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	SRAM Merger Interface Mux
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity SramMergeIf is
    port (
        clk : in std_ulogic;
        rst : in std_ulogic;

        -- Source Interface
        t_w : in std_ulogic;
        t_a : in unsigned(WORDWIDTH-1 downto 0);
        t_i : in std_ulogic_vector(WORDWIDTH-1 downto 0);
        t_o : out std_ulogic_vector(WORDWIDTH-1 downto 0);

        -- SRAM Interfaces
        s0w : out std_ulogic;
        s0a : out unsigned(6 downto 0);
        s0i : out std_ulogic_vector(7 downto 0);
        s0o : in  std_ulogic_vector(7 downto 0);
        
        s1w : out std_ulogic;
        s1a : out unsigned(6 downto 0);
        s1i : out std_ulogic_vector(7 downto 0);
        s1o : in  std_ulogic_vector(7 downto 0)
        
    );
end entity SramMergeIf;

architecture Rtl of SramMergeIf is
    signal sel, seld : std_ulogic;
begin
    sel_shift : entity work.n_shift1b
        generic map( DELAY => 1 )
        port map(
            clk => clk,
            rst => rst,
            i   => sel,
            o   => seld
    );

    mux : process(all)
        variable seli : std_ulogic;
    begin
        seli := t_a(WORDWIDTH-1);
        sel <= seli;

        -- Both SRAM banks may receive the source address and data directly.
        -- The inactive bank has write-enable low, and its read data is
        -- discarded by the delayed bank-select mux below. Masking these buses
        -- only inserted weak gates in front of the physically distant macro
        -- pins; it was not required for functional isolation.
        s0a <= t_a(WORDWIDTH-2 downto 0);
        s1a <= t_a(WORDWIDTH-2 downto 0);
        s0i <= t_i;
        s1i <= t_i;

        if seli = '1' then
            s1w <= t_w;
            s0w <= '0';
        else
            s0w <= t_w;
            s1w <= '0';
        end if;

        t_o <= s1o when seld = '1' else s0o;
    end process;
    
end architecture;
