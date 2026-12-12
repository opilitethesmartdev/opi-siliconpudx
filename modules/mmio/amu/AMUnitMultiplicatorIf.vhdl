----------------------------------------------------------------------------
-- Project		:	OPI-SiliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	Arithmetic & ML Unit Multiplicator Interface
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity AMUnitMultiplicatorIf is
    port (
        clk : in std_ulogic;
        rst : in std_ulogic;

        u : in std_ulogic;
        a : in std_ulogic_vector(WORDWIDTH-1 downto 0);
        b : in std_ulogic_vector(WORDWIDTH-1 downto 0);
        
        f : out std_ulogic;
        o : out std_ulogic_vector(WORDWIDTH*2-1 downto 0)
    );
end entity AMUnitMultiplicatorIf;

architecture rtl of AMUnitMultiplicatorIf is
    -- FSM Signals
        type s_t is (res, idl, ld, cal, fin);
        signal s, sn : s_t;
    -- Register & FF Signals
        signal reg, regff : reg_array_t(1 to WORDWIDTH-1);
        signal i, iff : unsigned((WORDWIDTH/2)-1 downto 0);
        signal an, aff : std_ulogic_vector(WORDWIDTH-1 downto 0);
        signal bn, bff : std_ulogic_vector(WORDWIDTH-1 downto 0);
        signal fn, fff : std_ulogic_vector(WORDWIDTH*2-1 downto 0);
begin
    -- FSM Processes
        ff: process(rst, clk)
        begin
            if rst = '1' then
                s <= res;

                regff <= (others => (others => '0'));
                iff <= (others => '0');
                aff <= (others => '0');
                bff <= (others => '0');
                fff <= (others => '0');
            elsif rising_edge(clk) then
                s <= sn;

                regff <= reg;
                iff <= i;
                aff <= an;
                bff <= bn;
                fff <= fn;
            end if;
        end process ff;
        
        fsm: process(all)
        begin
            case s is
                when res => sn <= idl;
                when idl => sn <= ld when u = '1' else idl;
                when ld  => sn <= cal;
                when cal => sn <= fin when iff = WORDWIDTH-1 else cal;
                when fin => sn <= res;
                when others => sn <= s;
            end case;
        end process fsm;
        
        main: process(all)
            variable index : integer;
            variable temp : std_ulogic_vector(WORDWIDTH*2-1 downto 0);
        begin
            temp := (others => '0');
            reg <= regff;
            an <= aff;
            bn <= bff;
            fn <= fff;
            i <= iff;
            
            f <= '0';
            o <= (others => '0');

            case s is
                when res =>
                    reg <= (others => (others => '0'));
                    an <= (others => '0');
                    bn <= (others => '0');
                    fn <= (others => '0');
                    i <= (others => '0');
                when idl =>
                    an <= a;
                    bn <= b;
                when ld  =>
                    fn(WORDWIDTH-1 downto 0) <= bff when aff(0) = '1' else (others => '0');

                    for x in 1 to WORDWIDTH-1 loop
                        reg(x) <= bff when aff(x) = '1' else (others => '0');
                    end loop;

                    i <= iff + 1;
                when cal =>
                    i <= iff + 1;

                    index := to_integer(iff);
                    temp(WORDWIDTH+index-1 downto index) := reg(index);
                    fn <= std_ulogic_vector(unsigned(fff) + unsigned(temp));
                when fin =>
                    f <= '1';
                    o <= fff;
                when others =>
            end case;
        end process main;
    
    
end architecture rtl;