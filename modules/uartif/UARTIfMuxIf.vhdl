----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	UART Mux Interface
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.uart_pkg.all;
use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity UARTIfMuxIf is
    port (
        sel : in std_ulogic;

        -- UART Interface
        rx_av  : in  std_ulogic;
        rx_o   : in  std_ulogic_vector(UWW - 1 downto 0);
        rx_ack : out std_ulogic;
        tx_en  : out std_ulogic;
        tx_i   : out std_ulogic_vector(UWW-1 downto 0);
        tx_fin : in std_ulogic;
        tx_rdy : in  std_ulogic;

        -- UART output 0 interface
        rx_0_av  : out std_ulogic;
        rx_0_o   : out std_ulogic_vector(UWW - 1 downto 0);
        rx_0_ack : in  std_ulogic;
        tx_0_en  : in std_ulogic;
        tx_0_i   : in std_ulogic_vector(UWW-1 downto 0);
        tx_0_fin : out std_ulogic;
        tx_0_rdy : out std_ulogic;

        -- UART output 1 interface
        rx_1_av  : out std_ulogic;
        rx_1_o   : out std_ulogic_vector(UWW - 1 downto 0);
        rx_1_ack : in  std_ulogic;
        tx_1_en  : in std_ulogic;
        tx_1_i   : in std_ulogic_vector(UWW-1 downto 0);
        tx_1_fin : out std_ulogic;
        tx_1_rdy : out std_ulogic
        
    );
end entity UARTIfMuxIf;

architecture rtl of UARTIfMuxIf is
begin
    mux : process(all)
    begin
        if sel = '1' then
            rx_1_av  <= rx_av;
            rx_1_o   <= rx_o;
            tx_1_fin <= tx_fin;
            tx_1_rdy <= tx_rdy;
            rx_0_av  <= '0';
            rx_0_o   <= (others => '0');
            tx_0_fin <= '0';
            tx_0_rdy <= '0';

            rx_ack <= rx_1_ack;
            tx_en  <= tx_1_en;
            tx_i   <= tx_1_i;
        else
            rx_1_av  <= '0';
            rx_1_o   <= (others => '0');
            tx_1_fin <= '0';
            tx_1_rdy <= '0';
            rx_0_av  <= rx_av;
            rx_0_o   <= rx_o;
            tx_0_fin <= tx_fin;
            tx_0_rdy <= tx_rdy;

            rx_ack <= rx_0_ack;
            tx_en  <= tx_0_en;
            tx_i   <= tx_0_i;
        end if;
    end process mux;
end architecture rtl;