----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	Serial Memory Slave Interface
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.sm_pkg.all;
use work.core_pkg.all;
use work.instruction_pkg.all;

entity SerialMemorySlaveIf is
    port (
        clk : in std_ulogic;
        rst : in std_ulogic;

        -- Memory Interface
        ten  : in std_ulogic;
        doe  : out std_ulogic_vector(SM_W - 1 downto 0);
        dso  : out std_ulogic_vector(SM_W - 1 downto 0);
        dsi  : in std_ulogic_vector(SM_W - 1 downto 0);

        -- Application Interface
        req_en : out std_ulogic;
        req_ad : out std_ulogic_vector(SM_AW-1 downto 0);

        req_ack : in std_ulogic;
        req_ins : in std_ulogic_vector(SM_DW-1 downto 0)
    );
end entity SerialMemorySlaveIf;

architecture rtl of SerialMemorySlaveIf is
    -- FSM Signals
        type s_t is (res, idl, a0, a1, p, d0, d1, d2);
        signal s, sn : s_t;
    
    -- FF Signals    
        signal a, aff : std_ulogic_vector(SM_AW - 1 downto 0);
        signal d, dff : std_ulogic_vector(SM_DW - 1 downto 0);
begin
    -- FSM Processes
        ff: process(rst, clk)
        begin
            if rst = '1' then
                s <= res;

                aff <= (others => '0');
                dff <= (others => '0');
            elsif rising_edge(clk) then
                s <= sn;

                aff <= a;
                dff <= d;
            end if;
        end process ff;
        
        fsm: process(all)
        begin
            case s is
                when res => sn <= idl;
                when idl => sn <= a0 when ten = '1' else idl;
                when a0  => sn <= a1;
                when a1  => sn <= p;
                when p   => sn <= d0;
                when d0  => sn <= d1;
                when d1  => sn <= d2;
                when d2  => sn <= res;
                when others => sn <= s;
            end case;
        end process fsm;
        
        main: process(all)
        begin
            a <= aff;
            d <= dff;

            dso <= (others => '0');
            doe <= (others => '0');
            
            req_en <= '0';
            req_ad <= (others => '0');

            case s is
                when res =>
                    a <= (others => '0');
                    d <= (others => '0');
                when idl =>
                when a0  =>
                    a(SM_W-1 downto 0) <= dsi;
                when a1  =>
                    a(SM_W*2-1 downto SM_W) <= dsi;
                    req_en <= '1';
                    req_ad <= dsi & a(SM_W-1 downto 0);
                when p   =>
                    req_en <= '1';
                    req_ad <= aff;
                when d0  => doe <= (others => '1');
                    if req_ack = '0' then
                        d <= newinst(0, 0, mss, 0, 0);
                    else
                        d <= req_ins;
                    end if;

                    dso <= d(SM_W-1 downto 0);
                when d1  => doe <= (others => '1');
                    dso <= dff(SM_W*2-1 downto SM_W);
                when d2  => doe <= (others => '1');
                    dso <= dff(SM_W*3-1 downto SM_W*2);
                when others =>
            end case;
        end process main;
end architecture rtl;