----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	SRAM Mux Interface
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity SramCrossoverIf is
    port (
        sel : in std_ulogic; -- straight when 0, crossed when 1

        -- Source interface A
        taw : in std_ulogic;
        taa : in unsigned(WORDWIDTH-1 downto 0);
        tai : in std_ulogic_vector(WORDWIDTH-1 downto 0);
        tao : out std_ulogic_vector(WORDWIDTH-1 downto 0);

        -- Source interface B
        tbw : in std_ulogic;
        tba : in unsigned(WORDWIDTH-1 downto 0);
        tbi : in std_ulogic_vector(WORDWIDTH-1 downto 0);
        tbo : out std_ulogic_vector(WORDWIDTH-1 downto 0);
        
        -- SRAM Merged A
        saw : out std_ulogic;
        saa : out unsigned(WORDWIDTH-1 downto 0);
        sai : out std_ulogic_vector(WORDWIDTH-1 downto 0);
        sao : in  std_ulogic_vector(WORDWIDTH-1 downto 0);
        
        -- SRAM Merged B
        sbw : out std_ulogic;
        sba : out unsigned(WORDWIDTH-1 downto 0);
        sbi : out std_ulogic_vector(WORDWIDTH-1 downto 0);
        sbo : in  std_ulogic_vector(WORDWIDTH-1 downto 0)
    );
end entity SramCrossoverIf;

architecture Rtl of SramCrossoverIf is
begin
    mux: process(all)
    begin
        if sel = '1' then
            sbw <= taw;
            sba <= taa;
            sbi <= tai;

            saw <= tbw;
            saa <= tba;
            sai <= tbi;
            
            tao <= sbo;
            tbo <= sao;
        else
            sbw <= tbw;
            sba <= tba;
            sbi <= tbi;

            saw <= taw;
            saa <= taa;
            sai <= tai;
            
            tao <= sao;
            tbo <= sbo;
        end if;
    end process mux;
end architecture;