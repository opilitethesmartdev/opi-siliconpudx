----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	UART Clock Generator
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.uart_pkg.all;
use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity UartClkIf is
    port (
        clk : in std_ulogic;
        rst : in std_ulogic;
        en  : in std_ulogic;

        ticks : in std_ulogic_vector(3 downto 0);

        cx : out std_ulogic;
        cy : out std_ulogic
    );
end entity UartClkIf;

architecture rtl of UartClkIf is
    signal cdc : unsigned(15 downto 0);
    signal preset : unsigned(10 downto 0);
begin
    seq : process(rst, clk)
        begin
            if rst = '1' then
                cdc <= (others => '0');
                cx <= '0';
                cy <= '0';
            elsif rising_edge(clk) then
                cx <= '0';
                cy <= '0';

                if en = '1' then
                    if cdc = preset-1 then
                        cdc <= (others => '0');
                        cx <= '1';
                    else                
                        if cdc = (preset/2)-1 then
                            cy <= '1';
                        end if;
                        
                        cdc <= cdc + 1;
                    end if;
                else
                    cdc <= (others => '0'); -- auto-reset on en = 0
                end if;
            end if;
        end process seq;


    preset_lut : process(ticks)
        begin
            case ticks is
                when x"0" =>   preset <= to_unsigned(2604, 11); -- 9600
                when x"1" =>   preset <= to_unsigned(1302, 11); -- 19200
                when x"2" =>   preset <= to_unsigned(651,  11); -- 38400
                when x"3" =>   preset <= to_unsigned(434,  11); -- 57600
                when x"4" =>   preset <= to_unsigned(217,  11); -- 115200
                when x"5" =>   preset <= to_unsigned(109,  11); -- 230400
                when x"6" =>   preset <= to_unsigned(54,   11); -- 460800
                when x"7" =>   preset <= to_unsigned(27,   11); -- 921600
                when others => preset <= to_unsigned(217 , 11); -- Default: 115200
            end case;
        end process preset_lut;
end architecture rtl;