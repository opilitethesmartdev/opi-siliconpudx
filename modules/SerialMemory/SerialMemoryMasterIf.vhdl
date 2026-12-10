----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	8-wire serial interface to external memory
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.sm_pkg.all;
use work.core_pkg.all;
use work.register_pkg.all;

entity SerialMemoryMasterIf is
    port (
        clk : in std_ulogic;
        rst : in std_ulogic;

        -- Memory Interface
        ten  : out std_ulogic;
        doe  : out std_ulogic_vector(SM_W - 1 downto 0);
        dmo  : out std_ulogic_vector(SM_W - 1 downto 0);
        dmi  : in std_ulogic_vector(SM_W - 1 downto 0);
        
        -- Control interface
        cmd   : in std_ulogic_vector(1 downto 0); -- [en][fin]
        addr : in unsigned(SM_AW - 1 downto 0);
        dso  : out std_ulogic_vector(SM_W*3 - 1 downto 0)
    );
end entity SerialMemoryMasterIf;

architecture rtl of SerialMemoryMasterIf is
    -- FSM Signals
        type s_t is (res, idl, a0, a1, w, d0, d1, d2, fin);
        signal s, sn : s_t;

    -- State signals
        signal sen : std_ulogic;

    -- Data flipflops
        signal i_addr : unsigned(SM_AW - 1 downto 0);
        signal so, soff : std_ulogic_vector(SM_W*3-1 downto 0);
begin
    -- Data FF process
        seq : process(rst, clk)
        begin
            if rst = '1' then
                i_addr <= (others => '0');
            elsif rising_edge(clk) then
                i_addr <= addr when sen = '0' else i_addr;
            end if;
        end process seq;
    -- FSM Processes
        ff: process(rst, clk)
        begin
            if rst = '1' then
                s <= res;

                soff <= (others => '0');
            elsif rising_edge(clk) then
                s <= sn;

                soff <= so;
            end if;
        end process ff;
        
        fsm: process(all)
        begin
            case s is
                when res => sn <= idl;
                when idl => sn <= a0 when cmd(1) = '1' else idl;
                when a0  => sn <= a1;
                when a1  => sn <= w;
                when w   => sn <= d0;
                when d0  => sn <= d1;
                when d1  => sn <= d2;
                when d2  => sn <= fin;
                when fin => sn <= res when cmd(0) = '1' else fin;
                when others => sn <= s;
            end case;
        end process fsm;
        
        main: process(all)
            variable addrslice : std_ulogic_vector(SM_AW-1 downto 0);
        begin
            addrslice := (others => '0');

            doe <= (others => '0');
            dmo <= (others => '0');
            dso <= (others => '0');
            so <= soff;

            case s is
                when res =>
                    so <= (others => '0');
                when idl =>
                when a0  =>
                    doe <= (others => '1');

                    addrslice := std_ulogic_vector(addr);
                    dmo <= addrslice(SM_W-1 downto 0);
                when a1  =>
                    doe <= (others => '1');

                    addrslice := std_ulogic_vector(addr);
                    dmo <= addrslice(SM_W*2-1 downto SM_W);
                when w   =>
                when d0  =>
                    so(SM_W-1 downto 0) <= dmi;
                when d1  =>
                    so(SM_W*2-1 downto SM_W) <= dmi;
                when d2  =>
                    so(SM_W*3-1 downto SM_W*2) <= dmi;
                    dso <= dmi & soff(SM_W*2-1 downto 0);
                when fin =>
                    dso <= soff;
                when others =>
            end case;
        end process main;

    -- Combinatorial logic
        sen <= '1' when cmd(1) = '1' else '0' when s = res or s = idl or s = fin else '1';
        ten <= sen;
end architecture rtl;