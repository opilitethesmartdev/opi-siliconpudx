----------------------------------------------------------------------------
-- Project		:	OPI-SiliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	Boolean Operations MMIO-bound engine
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity BooleanOperationsEngine is
    port (
        clk : in std_ulogic;
        rst : in std_ulogic;

        mmmu : in  std_ulogic;
        mmsu : out std_ulogic;

        mmmx : in std_ulogic_vector(WORDWIDTH-1 downto 0); 
        mmma : in std_ulogic_vector(WORDWIDTH-1 downto 0); 
        mmmb : in std_ulogic_vector(WORDWIDTH-1 downto 0); 

        mmmq : out std_ulogic_vector(WORDWIDTH-1 downto 0) 
        
    );
end entity BooleanOperationsEngine;

architecture rtl of BooleanOperationsEngine is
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

            mmsu <= '0';
            mmmq <= (others => '0');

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

                        -- Boolean operations
                        when x"00" => q <= aff and bff;
                        when x"01" => q <= aff or bff;
                        when x"02" => q <= aff xor bff;
                        when x"03" => q <= not aff;
                        when x"04" => q <= not (aff and bff);
                        when x"05" => q <= not (aff or bff);
                        when x"06" => q <= not (aff xor bff);
                        when x"07" => q <= not bff;
                        when x"08" => q <= aff and not bff;

                        -- Shifts and rotations
                        when x"09" =>
                            q <= std_ulogic_vector(
                                shift_left(unsigned(aff), to_integer(unsigned(bff(2 downto 0)))));

                        when x"0A" =>
                            q <= std_ulogic_vector(
                                shift_right(unsigned(aff), to_integer(unsigned(bff(2 downto 0)))));

                        when x"0B" =>
                            q <= std_ulogic_vector(
                                rotate_left(unsigned(aff), to_integer(unsigned(bff(2 downto 0)))));

                        when x"0C" =>
                            q <= std_ulogic_vector(
                                rotate_right(unsigned(aff), to_integer(unsigned(bff(2 downto 0)))));

                        when x"0D" =>
                            q <= std_ulogic_vector(
                                shift_right(signed(aff), to_integer(unsigned(bff(2 downto 0)))));

                        -- Reduction operations
                        when x"0E" => q <= "0000000" & (or aff);
                        when x"0F" => q <= "0000000" & (and aff);
                        when x"10" => q <= "0000000" & (xor aff);
                        when x"11" => q <= "0000000" & (not (or aff));
                        when x"12" => q <= "0000000" & (not (and aff));
                        when x"13" => q <= "0000000" & (not (xor aff));

                        -- Count leading zeros
                        when x"14" =>
                            if aff(7) = '1' then q <= x"00";
                            elsif aff(6) = '1' then q <= x"01";
                            elsif aff(5) = '1' then q <= x"02";
                            elsif aff(4) = '1' then q <= x"03";
                            elsif aff(3) = '1' then q <= x"04";
                            elsif aff(2) = '1' then q <= x"05";
                            elsif aff(1) = '1' then q <= x"06";
                            elsif aff(0) = '1' then q <= x"07";
                            else q <= x"08";
                            end if;

                        -- Count trailing zeros
                        when x"15" =>
                            if aff(0) = '1' then q <= x"00";
                            elsif aff(1) = '1' then q <= x"01";
                            elsif aff(2) = '1' then q <= x"02";
                            elsif aff(3) = '1' then q <= x"03";
                            elsif aff(4) = '1' then q <= x"04";
                            elsif aff(5) = '1' then q <= x"05";
                            elsif aff(6) = '1' then q <= x"06";
                            elsif aff(7) = '1' then q <= x"07";
                            else q <= x"08";
                            end if;

                        -- Population count
                        when x"16" =>
                            q <= std_ulogic_vector(
                                resize(unsigned'("0000000" & aff(0)), 8) +
                                resize(unsigned'("0000000" & aff(1)), 8) +
                                resize(unsigned'("0000000" & aff(2)), 8) +
                                resize(unsigned'("0000000" & aff(3)), 8) +
                                resize(unsigned'("0000000" & aff(4)), 8) +
                                resize(unsigned'("0000000" & aff(5)), 8) +
                                resize(unsigned'("0000000" & aff(6)), 8) +
                                resize(unsigned'("0000000" & aff(7)), 8));

                        -- Bit reversal
                        when x"17" =>
                            q <= aff(0) & aff(1) & aff(2) & aff(3) &
                                aff(4) & aff(5) & aff(6) & aff(7);

                        -- Nibble swap
                        when x"18" =>
                            q <= aff(3 downto 0) & aff(7 downto 4);

                        -- Sign extension
                        when x"19" =>
                            q <= (others => aff(7));

                        -- Count leading sign bits, excluding sign bit
                        when x"1A" =>
                            if aff(6) /= aff(7) then q <= x"00";
                            elsif aff(5) /= aff(7) then q <= x"01";
                            elsif aff(4) /= aff(7) then q <= x"02";
                            elsif aff(3) /= aff(7) then q <= x"03";
                            elsif aff(2) /= aff(7) then q <= x"04";
                            elsif aff(1) /= aff(7) then q <= x"05";
                            elsif aff(0) /= aff(7) then q <= x"06";
                            else q <= x"07";
                            end if;

                        -- Unsigned comparisons
                        when x"1B" =>
                            if unsigned(aff) < unsigned(bff) then q <= x"01"; end if;

                        when x"1C" =>
                            if unsigned(aff) > unsigned(bff) then q <= x"01"; end if;

                        when x"1D" =>
                            if unsigned(aff) <= unsigned(bff) then q <= x"01"; end if;

                        when x"1E" =>
                            if unsigned(aff) >= unsigned(bff) then q <= x"01"; end if;

                        -- Signed comparisons (two's complement)
                        when x"1F" =>
                            if signed(aff) < signed(bff) then q <= x"01"; end if;

                        when x"20" =>
                            if signed(aff) > signed(bff) then q <= x"01"; end if;

                        when x"21" =>
                            if signed(aff) <= signed(bff) then q <= x"01"; end if;

                        when x"22" =>
                            if signed(aff) >= signed(bff) then q <= x"01"; end if;

                        when others =>
                    end case;
                when wb  =>
                        mmsu <= '1';
                        mmmq <= qff;
                when others =>
            end case;
        end process main;
    
end architecture rtl;