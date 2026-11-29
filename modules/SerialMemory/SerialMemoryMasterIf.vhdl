----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	8-wire serial interface to external memory
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.core_pkg.all;
use work.register_pkg.all;

entity SerialMemoryMasterIf is
    generic(
        SW : natural := 8;
        DW : natural := 24;
        AW : natural := 16
    );
    port (
        clk : in std_ulogic;
        rst : in std_ulogic;

        -- Memory Interface
        doe  : out std_ulogic_vector(SW - 1 downto 0);
        dmo  : out std_ulogic_vector(SW - 1 downto 0);
        dmi  : in std_ulogic_vector(SW - 1 downto 0);
        
        -- Control interface
        cmd : in std_ulogic_vector(1 downto 0); --[rd][wr]; xor = en
        addr : in unsigned(AW - 1 downto 0);
        dso : in std_ulogic_vector(DW - 1 downto 0);
        dsi : out std_ulogic_vector(DW - 1 downto 0)
    );
end entity SerialMemoryMasterIf;

architecture rtl of SerialMemoryMasterIf is
begin
end architecture rtl;