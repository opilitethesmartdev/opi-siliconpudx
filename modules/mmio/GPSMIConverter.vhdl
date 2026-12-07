----------------------------------------------------------------------------
-- Project		:	OPI-SiliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	General Purpose Serial MMIO Interface
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity GPSMIConverter is
    generic(
        DIR : natural := 0 -- 1=output;0=input
    );
    port (
        clk : in std_ulogic;
        rst : in std_ulogic;

        gpsmi_o_en : in  std_ulogic;
        gpsmi_mm_i : in  std_ulogic_vector(WORDWIDTH-1 downto 0);
        gpsmi_o    : out std_ulogic;

        gpsmi_mm_o : out std_ulogic_vector(WORDWIDTH-1 downto 0);
        gpsmi_u : out std_ulogic;
        gpsmi_i : in  std_ulogic
    );
end entity GPSMIConverter;

architecture rtl of GPSMIConverter is
    signal shift : std_ulogic_vector(WORDWIDTH-1 downto 0);
    signal cnt : unsigned(3 downto 0);

    signal tb : std_ulogic;
begin
    proc_out : if DIR = 1 generate
        process(rst, clk)
        begin
            if rst = '1' then
                shift <= (others => '0');
                cnt <= (others => '0');
                gpsmi_o <= '0';
            elsif rising_edge(clk) then
                if gpsmi_o_en = '1' then
                    cnt <= cnt + 1;
                    if cnt = 0 then
                        shift <= gpsmi_mm_i;

                        gpsmi_o <= '1';
                    elsif cnt < 8 then
                        shift <= '0' & shift(WORDWIDTH-1 downto 1);
                        cnt <= cnt + 1;

                        gpsmi_o <= shift(0);
                    else
                    end if;
                else
                    shift <= (others => '0');
                    cnt <= (others => '0');
                    gpsmi_o <= '0';
                end if;
            end if;
        end process;
    end generate;      

    proc_in : if DIR = 0 generate
        process(rst, clk)
        begin
            if rst = '1' then
                tb <= '0';
                cnt <= (others => '0');
                shift <= (others => '0');
                gpsmi_mm_o <= (others => '0');
                gpsmi_u <= '0';
            elsif rising_edge(clk) then
                if tb = '1' then
                    tb <= '1';
                    cnt <= cnt + 1;
                    shift <= gpsmi_i & shift(WORDWIDTH-1 downto 1);

                    if cnt = 8 then
                        tb <= '0';
                        gpsmi_mm_o <= shift;
                        gpsmi_u <= '1';
                    end if;
                else
                    tb <= gpsmi_i;
                    cnt <= (others => '0');
                    shift <= (others => '0');
                    gpsmi_mm_o <= (others => '0');
                    gpsmi_u <= '0';
                end if;
            end if;
        end process;
    end generate;
end architecture rtl;