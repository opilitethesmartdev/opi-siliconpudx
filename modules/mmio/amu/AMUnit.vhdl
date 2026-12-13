----------------------------------------------------------------------------
-- Project		:	OPI-SiliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	Arithmetic & ML Unit
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity AMUnit is
    port (
        clk : in std_ulogic;
        rst : in std_ulogic;

        mmmu : in  std_ulogic;
        mmsu : out std_ulogic;

        mm_x : in std_ulogic_vector(WORDWIDTH-1 downto 0);
        mm_a : in std_ulogic_vector(WORDWIDTH-1 downto 0);
        mm_b : in std_ulogic_vector(WORDWIDTH-1 downto 0);

        mm_o : out reg_array_t(0 to 3)        
    );
end entity AMUnit;

architecture rtl of AMUnit is
    type arr_t is array(0 to 7) of reg_array_t(0 to 3);

    signal iu : std_ulogic_vector(2 downto 0);
    signal io : arr_t;
begin
    -- Subentities
    -- Common Memory Interface
        commi : process(rst, clk) begin
            if rst = '1' then mm_o <= (others => (others => '0')); mmsu <= '0';
            elsif rising_edge(clk) then
                for i in 0 to 7 loop
                    if iu(i) = '1' then
                        mm_o <= io(i);
                    end if;
                end loop;
            end if;
        end process commi;

    
    
end architecture rtl;