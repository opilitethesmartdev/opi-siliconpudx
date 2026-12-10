----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	UART Toplevel Interface
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.uart_pkg.all;
use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity UartIf is
    port (
        clk : in std_ulogic;
        rst : in std_ulogic;
        
        ticks : in std_ulogic_vector(DIVW-1 downto 0);
        
        -- UART Interface
        rx: in  std_ulogic;
        tx: out std_ulogic;
        
        --RX Application Interface
        rx_av  : out std_ulogic;
        rx_o   : out std_ulogic_vector(UWW - 1 downto 0);
        rx_ack : in  std_ulogic;

        -- TX Application Interface
        tx_en  : in std_ulogic;
        tx_i   : in std_ulogic_vector(UWW-1 downto 0);
        tx_fin : out std_ulogic;
        tx_rdy : out std_ulogic
    );
end entity UartIf;

architecture rtl of UartIf is
begin
    txif : entity work.UartTxIf
        port map(
            clk => clk,
            rst => rst,
            ticks => ticks,
            tx  => tx,
            en  => tx_en,
            i   => tx_i,
            fin => tx_fin,
            rdy => tx_rdy
    );
    rxif : entity work.UartRxIf
        port map(
            clk => clk,
            rst => rst,
            ticks => ticks,
            rx  => rx,
            av  => rx_av,
            o   => rx_o,
            ack => rx_ack
    );
end architecture rtl;