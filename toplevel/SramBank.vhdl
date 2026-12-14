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

entity SramBank is
    port (
        clk : in std_ulogic;

        saw0 : in  std_ulogic;
        saa0 : in  unsigned(6 downto 0);
        sai0 : in  std_ulogic_vector(7 downto 0);
        sao0 : out std_ulogic_vector(7 downto 0);

        saw1 : in  std_ulogic;
        saa1 : in  unsigned(6 downto 0);
        sai1 : in  std_ulogic_vector(7 downto 0);
        sao1 : out std_ulogic_vector(7 downto 0);

        sbw0 : in  std_ulogic;
        sba0 : in  unsigned(6 downto 0);
        sbi0 : in  std_ulogic_vector(7 downto 0);
        sbo0 : out std_ulogic_vector(7 downto 0);

        sbw1 : in  std_ulogic;
        sba1 : in  unsigned(6 downto 0);
        sbi1 : in  std_ulogic_vector(7 downto 0);
        sbo1 : out std_ulogic_vector(7 downto 0)
    );
end entity SramBank;

architecture Rtl of SramBank is
begin
    esram_a : entity work.esram
        generic map(
            IS_DP => true
        )
        port map(
            clk   => clk,
            wren0 => saw0,
            addr0 => saa0,
            di0   => sai0,
            do0   => sao0,

            wren1 => saw1,
            addr1 => saa1,
            di1   => sai1,
            do1   => sao1
        );
    esram_b : entity work.esram
        generic map(
            IS_DP => true
        )
        port map(
            clk   => clk,
            wren0 => sbw0,
            addr0 => sba0,
            di0   => sbi0,
            do0   => sbo0,

            wren1 => sbw1,
            addr1 => sba1,
            di1   => sbi1,
            do1   => sbo1
        );
end architecture;end architecture;