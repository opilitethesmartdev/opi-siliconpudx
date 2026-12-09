----------------------------------------------------------------------------
-- Project		:	OPI-SiliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	Bitwise Operations MMIO-bound engine
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity BitwiseOperationsEngine is
    port (
        clk : in std_ulogic;
        rst : in std_ulogic;

        mmmu : in  std_ulogic;
        mmsu : out std_ulogic;

        mmmx : in std_ulogic_vector(WORDWIDTH-1 downto 0); 
        mmma : in std_ulogic_vector(WORDWIDTH-1 downto 0); 
        mmmb : in std_ulogic_vector(WORDWIDTH-1 downto 0); 

        mmmq : out std_ulogic_vector(WORDWIDTH-1 downto 0); 
        
    );
end entity BitwiseOperationsEngine;

architecture rtl of BitwiseOperationsEngine is
    -- FSM Signals
        type s_t is (res, idl, op, wb);
        signal s, sn : s_t;
    
    -- FF signals
    signal q, qff : std_ulogic_vector(WORDWIDTH-1 downto 0);
    signal x, xff : std_ulogic_vector(WORDWIDTH-1 downto 0);
    signal a, aff : std_ulogic_vector(WORDWIDTH-1 downto 0);
    signal b, bff : std_ulogic_vector(WORDWIDTH-1 downto 0);
begin
    -- FSM Processes
        ff: process(rst, clk)
        begin
            if rst = '1' then
                s <= res;

                xff <= (others => '0');
                aff <= (others => '0');
                bff <= (others => '0');
                qff <= (others => '0');
            elsif rising_edge(clk) then
                s <= sn;

                xff <= x;
                aff <= a;
                bff <= b;
                qff <= q;
            end if;
        end process ff;
        
        fsm: process(all)
        begin
            case s is
                when res => sn <= idl;
                when idl => sn <= op when mmmu = '1' else idl;
                when op  => sn <= wb;
                when wb  => sn <= res;
                when others => sn <= s;
            end case;
        end process fsm;
        
        main: process(all)
        begin
            x <= xff;
            a <= aff;
            b <= bff;
            q <= qff;

            case s is
                when res =>
                    x <= (others => '0');
                    a <= (others => '0');
                    b <= (others => '0');
                    q <= (others => '0');
                when idl =>
                    x <= mmmx;
                    a <= mmma;
                    b <= mmmb;
                when op  =>
                    case xff is
                        when "10000000" => q <= not aff;
                        when others =>
                            q <= aff;
                    end case;
                when wb  =>
                when others =>
            end case;
        end process main;
    
end architecture rtl;