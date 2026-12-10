----------------------------------------------------------------------------
-- Project		:	OPI-SiliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	GPSMI Interface
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity GPSMIIf is
    port (
        clk : in std_ulogic;
        rst : in std_ulogic;

        gpsmi_mm_i : in  reg_array_t(0 to GPSMI_WO-1);
        gpsmi_mm_u : in std_ulogic_vector(GPSMI_WO-1 downto 0);
        gpsmi_mm_o : out reg_array_t(0 to GPSMI_WI-1);
        gpsmi_mm_n : out std_ulogic_vector(GPSMI_WI-1 downto 0);

        gpsmi_i : in  std_ulogic_vector(GPSMI_WI-1 downto 0);
        gpsmi_o : out std_ulogic_vector(GPSMI_WO-1 downto 0)
        
    );
end entity GPSMIIf;

architecture rtl of GPSMIIf is
    
begin
    in_gpsmi : for i in 0 to GPSMI_WI-1 generate
        gpsmi : entity work.GPSMIConverter
            generic map(
                DIR => 0
            )
            port map(
                clk        => clk,
                rst        => rst,
                gpsmi_o_en => '0',
                gpsmi_mm_i => (others => '0'),
                gpsmi_o    => open,
                gpsmi_mm_o => gpsmi_mm_o(i),
                gpsmi_u    => gpsmi_mm_n(i),
                gpsmi_i    => gpsmi_i(i)
        );
    end generate;

    out_gpsmi : for i in 0 to GPSMI_WO-1 generate
        gpsmi : entity work.GPSMIConverter
            generic map(
                DIR => 1
            )
            port map(
                clk        => clk,
                rst        => rst,
                gpsmi_o_en => gpsmi_mm_u(i),
                gpsmi_mm_i => gpsmi_mm_i(i),
                gpsmi_o    => gpsmi_o(i),
                gpsmi_mm_o => open,
                gpsmi_u    => open,
                gpsmi_i    => '0'
        );
    end generate;
    
    
end architecture rtl;