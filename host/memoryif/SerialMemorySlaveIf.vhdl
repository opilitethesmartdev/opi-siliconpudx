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

        -- SRAM Interface
        ram_en   : out std_ulogic;
        ram_wren : out std_ulogic;
        ram_mask : out std_ulogic_vector(IBWIDTH - 1 downto 0);
        ram_addr : out unsigned(INSTD - 1 downto 0);
        ram_dout : in std_ulogic_vector(IBWIDTH - 1 downto 0)

    );
end entity SerialMemorySlaveIf;

architecture rtl of SerialMemorySlaveIf is
    -- FSM Signals
        type s_t is (res, idl, a0, a1, p, d0, d1, d2);
        signal s, sn : s_t;
    
    -- FF Signals
        signal dsiff : std_ulogic_vector(SM_W - 1 downto 0);
begin
    -- Input delay process
        dl : process(rst, clk)
        begin
            if rst = '1' then
                dsiff <= (others => '0');
            elsif rising_edge(clk) then
                dsiff <= dsi;
            end if;
        end process dl;

    -- FSM Processes
        ff: process(rst, clk)
        begin
            if rst = '1' then
                s <= res;
            elsif rising_edge(clk) then
                s <= sn;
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
            case s is
                when res =>
                when idl =>
                when a0  =>
                when a1  =>
                when p   =>
                when d0  =>
                when d1  =>
                when d2  =>
                when others =>
            end case;
        end process main;
end architecture rtl;