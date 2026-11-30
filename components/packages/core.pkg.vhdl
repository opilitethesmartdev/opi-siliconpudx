----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	Core utils package
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package core_pkg is
    -- General
        constant WORDWIDTH : natural := 8;
    
    -- Clock divider
        constant CLOCKDIV : natural := 5;
        constant C_WIDTH : natural := 3;

        type clk_rec_t is record
            i_n  : std_ulogic;
            o    : std_ulogic;
            o_n  : std_ulogic;
            en   : std_ulogic;
            advp : std_ulogic;
            advn : std_ulogic;
        end record;

    -- Phase config
        type phase_t is (d, f, a, e);

        type phase_rec_t is record
            o    : phase_t;
            advp : phase_t;
            adv  : std_ulogic;
        end record;

    -- Misc
        constant padding : std_ulogic_vector(63 downto 0) := (others => '0');
end package core_pkg;