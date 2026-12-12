----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	SRAM Mux Interface
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity SramMuxIf is
    port (
        sel : in std_ulogic;

        -- Source interface
        t_w : in std_ulogic;
        t_a : in unsigned(WORDWIDTH-1 downto 0);
        t_i : in std_ulogic_vector(WORDWIDTH-1 downto 0);
        t_o : out std_ulogic_vector(WORDWIDTH-1 downto 0);
        
        -- SRAM Merged A
        s0w : out std_ulogic;
        s0a : out unsigned(WORDWIDTH-1 downto 0);
        s0i : out std_ulogic_vector(WORDWIDTH-1 downto 0);
        s0o : in  std_ulogic_vector(WORDWIDTH-1 downto 0);
        
        -- SRAM Merged B
        s1w : out std_ulogic;
        s1a : out unsigned(WORDWIDTH-1 downto 0);
        s1i : out std_ulogic_vector(WORDWIDTH-1 downto 0);
        s1o : in  std_ulogic_vector(WORDWIDTH-1 downto 0)
    );
end entity SramMuxIf;

architecture Rtl of SramMuxIf is
begin
    mux: process(all)
    begin
        if sel = '1' then
            s1w <= t_w;
            s1a <= t_a;
            s1i <= t_i;

            s0w <= '0';
            s0a <= (others => '0');
            s0i <= (others => '0');

            t_o <= s1o;
        else
            s1w <= '0';
            s1a <= (others => '0');
            s1i <= (others => '0');

            s0w <= t_w;
            s0a <= t_a;
            s0i <= t_i;
            
            t_o <= s0o;
        end if;
    end process mux;
    
end architecture;