----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	Serial Memory package
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package sm_pkg is
    constant SM_W : natural := 8;
    constant SM_AW : natural := 16;
    constant SM_DW : natural := 24;

    constant SM_D : natural := 16;
end package sm_pkg;