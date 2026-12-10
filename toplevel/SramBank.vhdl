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
        sbo1 : out std_ulogic_vector(7 downto 0);

        scw0 : in  std_ulogic;
        sca0 : in  unsigned(6 downto 0);
        sci0 : in  std_ulogic_vector(7 downto 0);
        sco0 : out std_ulogic_vector(7 downto 0);

        scw1 : in  std_ulogic;
        sca1 : in  unsigned(6 downto 0);
        sci1 : in  std_ulogic_vector(7 downto 0);
        sco1 : out std_ulogic_vector(7 downto 0);

        sdw0 : in  std_ulogic;
        sda0 : in  unsigned(6 downto 0);
        sdi0 : in  std_ulogic_vector(7 downto 0);
        sdo0 : out std_ulogic_vector(7 downto 0);

        sdw1 : in  std_ulogic;
        sda1 : in  unsigned(6 downto 0);
        sdi1 : in  std_ulogic_vector(7 downto 0);
        sdo1 : out std_ulogic_vector(7 downto 0)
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
    esram_c : entity work.esram
        generic map(
            IS_DP => true
        )
        port map(
            clk   => clk,
            wren0 => scw0,
            addr0 => sca0,
            di0   => sci0,
            do0   => sco0,

            wren1 => scw1,
            addr1 => sca1,
            di1   => sci1,
            do1   => sco1
        );
    esram_d : entity work.esram
        generic map(
            IS_DP => true
        )
        port map(
            clk   => clk,
            wren0 => sdw0,
            addr0 => sda0,
            di0   => sdi0,
            do0   => sdo0,

            wren1 => sdw1,
            addr1 => sda1,
            di1   => sdi1,
            do1   => sdo1
        );


end architecture;