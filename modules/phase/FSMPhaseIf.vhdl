----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	Finite State Machine as Phase Interface
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity FSMPhaseIf is
    port (
        clk : in std_ulogic;
        rst : in std_ulogic
        
    );
end entity FSMPhaseIf;

architecture rtl of FSMPhaseIf is
    
begin

end architecture rtl;