----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	Registers utils package
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.core_pkg.all;

package register_pkg is
    -- General
        constant REGD : natural := 7;

        type reg_array_t is array(natural range<>) of std_ulogic_vector(WORDWIDTH - 1 downto 0);
    -- MMIO
        constant MMIOD : natural := 5;

        constant GPSMI_W : natural := 6;
    
    -- MMIO Addresses
        type addr_t is array(natural range<>) of natural;

        constant MM_A_GPSMII : addr_t(0 to 5) := (16#00#, 16#01#, 16#02#, 16#03#, 16#04#, 16#05#);

        constant MM_A_GPSMIO : addr_t(0 to 5) := (16#08#, 16#09#, 16#0A#, 16#0B#, 16#0C#, 16#0D#);

        constant MM_A_T3A : natural := 16#10#;
        constant MM_A_T3B : natural := 16#11#;
        constant MM_A_T3Q : natural := 16#12#;

        constant MM_A_RSC : natural := 16#13#;
        constant MM_A_RSA : natural := 16#14#;
        constant MM_A_RSI : natural := 16#15#;
        constant MM_A_RGS : addr_t(0 to 2) := (MM_A_RSC, MM_A_RSA, MM_A_RSI);
        constant MM_A_RSO : natural := 16#16#;

        constant MM_A_UTX : natural := 16#06#;
        constant MM_A_URX : natural := 16#07#;
        constant MM_A_UXO : addr_t(0 to 2) := (16#0E#, 16#0F#, 16#17#);

        constant MM_A_BPX : natural := 16#18#;
        constant MM_A_BPA : natural := 16#19#;
        constant MM_A_BPB : natural := 16#1A#;
        constant MM_A_BPO : natural := 16#1B#;

        constant MM_A_RNG : natural := 16#1C#;
        constant MM_A_STM : natural := 16#1D#;
        constant MM_A_STP : natural := 16#1E#;
        constant MM_A_MSL : natural := 16#1F#;
end package register_pkg;