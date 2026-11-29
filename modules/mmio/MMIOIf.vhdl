----------------------------------------------------------------------------
-- Project		:	OPI-SiliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	Memory Mapped IO Interface
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity MMioIf is
    generic(
        W : natural := 8
    );
    port (
        clk : in std_ulogic;
        rst : in std_ulogic;

        en : in std_ulogic;
        ri : in std_ulogic_vector(WORDWIDTH - 1 downto 0);
        ro : out std_ulogic_vector(W - 1 downto 0)
    );
end MMioIf ;

architecture rtl of MMioIf is
begin
    seq: process(rst, clk)
    begin
        if rst = '1' then
            ro <= (others => '0');
        elsif rising_edge(clk) then
            ro <= ri(W-1 downto 0) when en = '1';
        end if;
    end process seq;
end architecture ; -- rtl