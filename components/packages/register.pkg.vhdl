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
    
    -- MMIO Addresses
        constant MM_A_GPSMI0I : natural := 0;
        constant MM_A_GPSMI1I : natural := 1;
        constant MM_A_GPSMI2I : natural := 2;
        constant MM_A_GPSMI3I : natural := 3;
        constant MM_A_GPSMI4I : natural := 4;

        constant MM_A_GPSMI0O : natural := 8;
        constant MM_A_GPSMI1O : natural := 9;
        constant MM_A_GPSMI2O : natural := 10;
        constant MM_A_GPSMI3O : natural := 11;
        constant MM_A_GPSMI4O : natural := 12;
        constant MM_A_GPSMI5O : natural := 13;

        constant MM_A_WDE : natural := 5;
        constant MM_A_WJL : natural := 6;
        constant MM_A_WJH : natural := 7;
        constant MM_A_WIL : natural := 14;
        constant MM_A_WIH : natural := 15;

        constant MM_A_T3X : natural := 16;
        constant MM_A_T3A : natural := 17;
        constant MM_A_T3B : natural := 18;
        constant MM_A_T3Q : natural := 19;
        
        constant MM_A_RLC : natural := 20;
        constant MM_A_RLA : natural := 21;
        constant MM_A_RLI : natural := 22;
        constant MM_A_RLO : natural := 23;
        
        constant MM_A_JPH : natural := 24;
        constant MM_A_JPS : natural := 25;
        
        constant MM_A_IM0 : natural := 26;
        constant MM_A_IM1 : natural := 27;
        constant MM_A_IQV : natural := 28;
        constant MM_A_IQP : natural := 29;
        
        constant MM_A_UTX : natural := 30;
        constant MM_A_URX : natural := 31;

        constant MM_A_TM0 : natural := 32;
        constant MM_A_TM1 : natural := 33;
        constant MM_A_TM2 : natural := 34;
        constant MM_A_TM3 : natural := 35;
        constant MM_A_TM4 : natural := 36;

        constant MM_A_TC0 : natural := 40;
        constant MM_A_TC1 : natural := 41;
        constant MM_A_TC2 : natural := 42;
        constant MM_A_TC3 : natural := 43;
        constant MM_A_TC4 : natural := 44;
        
        constant MM_A_ROC : natural := 37;
        constant MM_A_ROI : natural := 38;
        constant MM_A_ROO : natural := 39;
        
        constant MM_A_MLX : natural := 45;
        constant MM_A_MLA : natural := 46;
        constant MM_A_MLB : natural := 47;
        
        constant MM_A_ML0 : natural := 52;
        constant MM_A_ML1 : natural := 53;
        constant MM_A_ML2 : natural := 54;
        constant MM_A_ML3 : natural := 55;
        
        constant MM_A_BPX : natural := 48;
        constant MM_A_BPA : natural := 49;
        constant MM_A_BPB : natural := 50;
        constant MM_A_BPO : natural := 51;
        
        constant MM_A_DVA : natural := 56;
        constant MM_A_DVB : natural := 57;
        constant MM_A_DVO : natural := 58;
        constant MM_A_DVR : natural := 59;
        
        constant MM_A_RNG : natural := 60;
        --constant MM_A_ : natural := 60;
        --constant MM_A_ : natural := 60;
        constant MM_A_STA : natural := 63;

    ---------------  MMIO ADDRESS MAP  -------------
    ----------0----1----2----3----4----5----6----7--
    -- 0x00 (G0I)(G1I)(G2I)(G3I)(G4I)[WDE][WJL][WJH]
    -- 0x08 [G0O][G1O][G2O][G3O][G4O][G5O][WIL][WIH]
    -- 0x10 [T3X][T3A][T3B](T3Q)[RLC][RLA][RLI](RLO)
    -- 0x18 [JPH][JPS][IM0][IM1][IQV][IQP][UTX](URX)
    -- 0x20 [TM0][TM1][TM2][TM3][TM4][ROC][ROI](ROO)
    -- 0x28 (TC0)(TC1)(TC2)(TC3)(TC4)[MLX][MLA][MLB]
    -- 0x30 [BPX][BPA][BPB](BPO)(ML0)(ML1)(ML2)(ML3)
    -- 0x38 [DVA][DVB](DVO)(DVR)[RNG]----------[STA]
end package register_pkg;