----------------------------------------------------------------------------
-- Project		:	OPI-SiliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	Hardware Division MMIO-bound engine
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity HardwareDivisionIf is
    port (
        clk : in std_ulogic;
        rst : in std_ulogic;

        mmmu : in  std_ulogic;
        mmma : in std_ulogic_vector(WORDWIDTH-1 downto 0); 
        mmmb : in std_ulogic_vector(WORDWIDTH-1 downto 0); 

        mmmr : out std_ulogic_vector(WORDWIDTH-1 downto 0); 
        mmmo : out std_ulogic_vector(WORDWIDTH-1 downto 0); 
        msur : out std_ulogic;
        msuo : out std_ulogic
    );
end entity HardwareDivisionIf;

architecture rtl of HardwareDivisionIf is
    -- FSM Signals
        type s_t is (res, idl, cal, wb);
        signal s, sn : s_t; 

    -- FF Signals
        signal c, cff : unsigned(3 downto 0);

        signal acc, accff : std_ulogic_vector(WORDWIDTH-1 downto 0);

        signal a, aff : std_ulogic_vector(WORDWIDTH-1 downto 0);
        signal b, bff : std_ulogic_vector(WORDWIDTH-1 downto 0);
        signal o, off : std_ulogic_vector(WORDWIDTH-1 downto 0);
        signal r, rff : std_ulogic_vector(WORDWIDTH-1 downto 0);
begin
    -- FSM Processes
        ff: process(rst, clk)
        begin
            if rst = '1' then
                s <= res;

                rff <= (others => '0');
                aff <= (others => '0');
                bff <= (others => '0');
                off <= (others => '0');
            elsif rising_edge(clk) then
                s <= sn;

                rff <= r;
                aff <= a;
                bff <= b;
                off <= o;
            end if;
        end process ff;
        
        fsm: process(all)
        begin
            case s is
                when res => sn <= idl;
                when idl => sn <= cal when mmmu = '1' else idl;
                when cal => sn <= wb when cff = 7 else cal;
                when wb  => sn <= res;
                when others => sn <= s;
            end case;
        end process fsm;
        
        main: process(all)
        begin
            case s is
                when res => sn <= idl;
                when idl => sn <= cal when mmmu = '1' else idl;
                when cal => sn <= wb when cff = 7 else cal;
                when wb  => sn <= res;
                when others =>
            end case;
        end process main;
end architecture rtl;