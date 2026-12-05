----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	Multi-byte UART Receiver Interface
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.uart_pkg.all;
use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity RegisterUARTIf is
    port (
        clk : in std_ulogic;
        rst : in std_ulogic;
        
        -- UART RX Application Interface
        rx_av  : in  std_ulogic;
        rx_o   : in  std_ulogic_vector(UWW - 1 downto 0);
        rx_ack : out std_ulogic;

        -- UART TX Application Interface
        tx_en  : out std_ulogic;
        tx_i   : out std_ulogic_vector(UWW-1 downto 0);
        tx_ack : out std_ulogic;
        tx_rdy : in  std_ulogic;
        tx_fin : in  std_ulogic;

        -- Register bank interface
        re_cmd  : out std_ulogic_vector(1 downto 0);
        re_addr : out unsigned(WORDWIDTH-1 downto 0);
        re_i : out std_ulogic_vector(WORDWIDTH-1 downto 0);
        re_o : in  std_ulogic_vector(WORDWIDTH-1 downto 0)
        
    );
end entity RegisterUARTIf;

architecture rtl of RegisterUARTIf is
    -- FSM Signals
        type s_t is (res, idl, pc, wa, wd, fd, rd, wt, tx);
        signal s, sn : s_t;
    
    -- State signals
        signal cmdv : std_ulogic;
        signal cmd, cmdff : std_ulogic;
begin
    -- FSM Processes
        ff: process(rst, clk)
        begin
            if rst = '1' then
                s <= res;

                cmdff <= (others => '0');
            elsif rising_edge(clk) then
                s <= sn;

                cmdff <= cmd;
            end if;
        end process ff;
        
        fsm: process(all)
        begin
            case s is
                when res => sn <= idl;
                when idl => sn <= pc when rx_av = '1' else idl;
                when pc  => sn <= wa when cmdv = '1' else res;
                when wa  => sn <= wd when (rx_av and cmdff) = '1'
                             else fd when (rx_av and not cmdff) = '1'
                             else wa;
                when wr  => sn <= fd when rx_av = '1' else wr;
                when fd  => sn <= rd;
                when rd  => sn <= wt;
                when wt  => sn <= tx when tx_rdy = '1' else wt;
                when tx  => sn <= res;
                when others => sn <= s;
            end case;
        end process fsm;
        
        main: process(all)
        begin
            case s is
                when res =>
                when idl =>
                when pc  =>
                when wa  =>
                when wr  =>
                when fd  =>
                when rd  =>
                when wt  =>
                when tx  =>
                when others =>
            end case;
        end process main;
end architecture rtl;