----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	PSRAM Package
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package psram_pkg is
    constant PS_DW : natural := 24;
    constant PS_AW : natural := 16;
end package psram_pkg;