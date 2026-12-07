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
        tx_rdy : in  std_ulogic;

        -- Register bank interface
        re_cmd  : out std_ulogic_vector(1 downto 0);
        re_addr : out unsigned(WORDWIDTH-1 downto 0);
        re_i : out std_ulogic_vector(WORDWIDTH-1 downto 0);
        re_o : in  std_ulogic_vector(WORDWIDTH-1 downto 0)
        
    );
end entity RegisterUARTIf;

architecture rtl of RegisterUARTIf is
    -- FSM Signals
        type s_t is (res, idl, pc, wa, la, wd, ld, fd, rd, wt, tx);
        signal s, sn : s_t;
    
    -- State signals
        signal cmdv : std_ulogic;
        signal cmd, cmdff : std_ulogic;
        signal p, pff : std_ulogic;

    -- Buffers
        signal rxn, rxff : uart_t(0 to 2);
        signal txn, txff : std_ulogic_vector(UWW-1 downto 0);
begin
    -- FSM Processes
        ff: process(rst, clk)
        begin
            if rst = '1' then
                s <= res;

                pff   <= '0';
                cmdff <= '0';
                rxff  <= (others => (others => '0'));
                txff  <= (others => '0');
            elsif rising_edge(clk) then
                s <= sn;

                pff   <= p;
                cmdff <= cmd;
                rxff  <= rxn;
                txff  <= txn;
            end if;
        end process ff;
        
        fsm: process(all)
        begin
            case s is
                when res => sn <= idl;
                when idl => sn <= pc when rx_av = '1' else idl;
                when pc  => sn <= wa when cmdv = '1' else res;
                when wa  => sn <= la when rx_av = '1' else wa;
                when la  => sn <= wd when cmdff = '1' else fd;
                when wd  => sn <= ld when rx_av = '1' else wd;
                when ld  => sn <= fd;
                when fd  => sn <= rd when pff = '1' else fd;
                when rd  => sn <= wt;
                when wt  => sn <= tx when tx_rdy = '1' else wt;
                when tx  => sn <= res;
                when others => sn <= s;
            end case;
        end process fsm;
        
        main: process(all)
        begin
            rx_ack <= '0';

            rxn <= rxff;
            txn <= txff;
            cmd <= cmdff;
            p <= pff;

            re_cmd  <= "00";
            re_addr <= (others => '0');
            re_i    <= (others => '0');

            tx_en <= '0';
            tx_i  <= (others => '0');

            cmdv <= '0';

            case s is
                when res =>
                    rxn <= (others => (others => '0'));
                    txn <= (others => '0');
                    cmd <= '0';
                    p <= '0';
                when idl =>
                when pc  =>
                    rx_ack <= '1';
                    rxn(0) <= rx_o;

                    cmdv <= '1' when rx_o(UWW-1 downto 1) = "0101101";
                    cmd <= rx_o(0) when cmdv = '1';
                when wa  =>
                when la  =>
                    rx_ack <= '1';

                    rxn(1) <= rx_o;
                when wd  =>
                when ld  =>
                    rx_ack <= '1';

                    rxn(2) <= rx_o;
                when fd  =>
                    p <= '1';
                    case rxff(0) is
                        when x"5A" =>
                            re_cmd  <= "10" when pff = '1';
                            re_addr <= unsigned(rxff(1)) when pff = '1';
                        when x"5B" =>
                            re_cmd  <= "01";
                            re_addr <= unsigned(rxff(1));
                            re_i    <= rxff(2);
                        when others =>
                    end case;
                when rd  =>
                    p <= '0';
                    case rxff(0) is
                        when x"5A" =>
                            txn <= re_o;
                        when x"5B" =>
                            txn <= x"FF";
                        when others =>
                    end case;
                when wt  =>
                when tx  =>
                    tx_en <= '1';
                    tx_i  <= txff;
                when others =>
            end case;
        end process main;
end architecture rtl;