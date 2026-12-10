----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	Phased Update Guard Interface
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity PhasedUpdateGuardIf is
    port (
        clk : in std_ulogic;
        rst : in std_ulogic;

        phase_allow : in std_ulogic;

        trq : in std_ulogic;
        o   : out std_ulogic
    );
end entity PhasedUpdateGuardIf;

architecture rtl of PhasedUpdateGuardIf is
    -- FSM Signals
        type s_t is (res, idl, awa, tog);
        signal s, sn : s_t;

    -- FF signals
        signal req, reqff : std_ulogic;
begin
    -- FSM Processes
        ff: process(rst, clk)
        begin
            if rst = '1' then
                s <= res;

                reqff <= '0';
            elsif rising_edge(clk) then
                s <= sn;
                
                reqff <= req;
            end if;
        end process ff;
        
        fsm: process(all)
        begin
            case s is
                when res => sn <= idl;
                when idl => sn <= awa when trq = '1' else idl;
                when awa => sn <= tog when phase_allow = '1' else awa;
                when tog => sn <= res;
                when others => sn <= s;
            end case;
        end process fsm;
        
        main: process(all)
        begin
            req <= reqff;

            case s is
                when res =>
                    req <= '0';
                when idl =>
                when awa =>
                when tog =>
                    req <= not reqff;
                when others =>
            end case;
        end process main;

    -- Combinatorial logic
        o <= reqff;
    
end architecture rtl;