----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	Interrupt loader interface
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity InterruptLoaderIf is
    port (
        clk : in std_ulogic;
        rst : in std_ulogic        
    );
end entity InterruptLoaderIf;

architecture Rtl of InterruptLoaderIf is
begin
end architecture;