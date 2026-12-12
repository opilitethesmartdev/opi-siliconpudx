----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	PSRAM Package
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package psram_pkg is
    constant PS_AW : natural := 21; -- Address width
    constant PS_DW : natural := 32; -- Data width
    constant PS_MW : natural := 4;  -- Mask width

    constant PS_BURST_LEN : natural := 4;
    
    type psram_burst_t is array(0 to PS_BURST_LEN-1) of std_ulogic_vector(PS_DW-1 downto 0);
    type psram_mask_t  is array(0 to PS_BURST_LEN-1) of std_ulogic_vector(PS_MW-1 downto 0);

end package psram_pkg;