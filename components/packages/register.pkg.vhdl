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
        constant MMIOD : natural := 6;

        constant GPSMI_WI : natural := 5;
        constant GPSMI_WO : natural := 6;
    
    -- MMIO Addresses
        type addr_t is array(natural range<>) of natural;

        constant MM_A_GPSMII : addr_t(0 to 4) := (16#00#, 16#01#, 16#02#, 16#03#, 16#04#);

        constant MM_A_GPSMIO : addr_t(0 to 5) := (16#08#, 16#09#, 16#0A#, 16#0B#, 16#0C#, 16#0D#);

        constant MM_A_WDE : natural := 16#05#;
        constant MM_A_WJL : natural := 16#06#;
        constant MM_A_WJH : natural := 16#07#;
        constant MM_A_WIL : natural := 16#0E#;
        constant MM_A_WIH : natural := 16#0F#;
        constant MM_A_WDG : addr_t(0 to 4) := (MM_A_WDE, MM_A_WJL, MM_A_WJH, MM_A_WIL, MM_A_WIH);

        constant MM_A_T3X : natural := 16#10#;
        constant MM_A_T3A : natural := 16#11#;
        constant MM_A_T3B : natural := 16#12#;
        constant MM_A_TTT : addr_t(0 to 2) := (MM_A_T3X, MM_A_T3A, MM_A_T3B);
        constant MM_A_T3Q : natural := 16#13#;
        
        constant MM_A_RSC : natural := 16#14#;
        constant MM_A_RSA : natural := 16#15#;
        constant MM_A_RSI : natural := 16#16#;
        constant MM_A_RGS : addr_t(0 to 2) := (MM_A_RSC, MM_A_RSA, MM_A_RSI);
        constant MM_A_RSO : natural := 16#17#;
        
        constant MM_A_IM0 : natural := 16#18#;
        constant MM_A_IM1 : natural := 16#19#;
        constant MM_A_IQV : natural := 16#1A#;
        constant MM_A_IQP : natural := 16#1B#;
        constant MM_A_IRQ : addr_t(0 to 3) := (MM_A_IM0, MM_A_IM1, MM_A_IQV, MM_A_IQP);
        
        constant MM_A_DVA : natural := 16#1C#;
        constant MM_A_DVB : natural := 16#1D#;
        constant MM_A_DVO : natural := 16#1E#;
        constant MM_A_DVR : natural := 16#1F#;

        constant MM_A_UTX : natural := 16#25#;
        constant MM_A_UXO : addr_t(0 to 2) := (MM_A_UTX, 16#3D#, 16#3E#, 16#3F#);
        constant MM_A_URX : natural := 16#26#;

        constant MM_A_TMI : addr_t(0 to 4) := (16#20#, 16#21#, 16#22#, 16#23#, 16#24#);
        constant MM_A_TMC : addr_t(0 to 4) := (16#28#, 16#29#, 16#2A#, 16#2B#, 16#2C#);
        
        constant MM_A_MLX : natural := 16#2d#;
        constant MM_A_MLA : natural := 16#2e#;
        constant MM_A_MLB : natural := 16#2f#;
        constant MM_A_MLI : addr_t(0 to 2) := (MM_A_MLX, MM_A_MLA, MM_A_MLB);
        constant MM_A_MLO : addr_t(0 to 3) := (16#34#, 16#35#, 16#36#, 16#37#);
        
        constant MM_A_BPX : natural := 16#30#;
        constant MM_A_BPA : natural := 16#31#;
        constant MM_A_BPB : natural := 16#32#;
        constant MM_A_BLP : addr_t(0 to 2) := (MM_A_BPX, MM_A_BPA, MM_A_BPB);
        constant MM_A_BPO : natural := 16#33#;
        
        constant MM_A_JPH : natural := 16#38#;
        constant MM_A_JPS : natural := 16#39#;
        constant MM_A_JPI : addr_t(0 to 1) := (MM_A_JPH, MM_A_JPS);
        
        constant MM_A_RNG : natural := 16#27#;
        constant MM_A_STM : natural := 16#3B#;
        constant MM_A_STP : natural := 16#3C#;
        constant MM_A_MSL : natural := 16#3D#;
end package register_pkg;