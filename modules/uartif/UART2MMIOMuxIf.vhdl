----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	UART Interface Mux and MMIO Converter Interface
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.uart_pkg.all;
use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity UART2MMIOMuxIf is
    port (
        clk : in std_ulogic;
        rst : in std_ulogic;
        sel : in std_ulogic;

        -- UART Interface
        rx_av  : in  std_ulogic;
        rx_o   : in  std_ulogic_vector(UWW - 1 downto 0);
        rx_ack : out std_ulogic;
        tx_en  : out std_ulogic;
        tx_i   : out std_ulogic_vector(UWW-1 downto 0);
        tx_fin : in std_ulogic;
        tx_rdy : in  std_ulogic;

        -- UART output interface
        rx_0_av  : out std_ulogic;
        rx_0_o   : out std_ulogic_vector(UWW - 1 downto 0);
        rx_0_ack : in  std_ulogic;
        tx_0_en  : in std_ulogic;
        tx_0_i   : in std_ulogic_vector(UWW-1 downto 0);
        tx_0_fin : out std_ulogic;
        tx_0_rdy : out std_ulogic;

        -- UART MMIO Interface
        cmd_1 : in std_ulogic_vector(WORDWIDTH-1 downto 0);
        sta_1 : out std_ulogic_vector(WORDWIDTH-1 downto 0);
        rx_1  : out std_ulogic_vector(WORDWIDTH-1 downto 0);
        tx_1  : in std_ulogic_vector(WORDWIDTH-1 downto 0)
        
    );
end entity UART2MMIOMuxIf;

architecture Rtl of UART2MMIOMuxIf is
    signal cycle : std_ulogic;
begin
    rx_0_av <= rx_av    when sel = '0' else '0';
    rx_0_o  <= rx_o     when sel = '0' else (others => '0');

    tx_en    <= tx_0_en when sel = '0' else '0';
    tx_i     <= tx_0_i  when sel = '0' else (others => '0');
    tx_0_fin <= tx_fin  when sel = '0' else '0';
    tx_0_rdy <= tx_rdy  when sel = '0' else '0';

    rx_ack  <= (rx_0_ack or cycle) when sel = '0' else (cmd_1(7) or cycle);

    sta_1 <= (rx_0_av & "00000" & tx_fin & tx_rdy) when sel = '1' else (others => '0');
    rx_1  <= rx_o when sel = '1' else (others => '0');
    tx_i <= tx_1 when sel = '1' else (others => '0');

    i_edger : entity work.edger
        generic map(
            polarity => "dual"
        )
        port map(
            clk => clk,
            rst => rst,
            i   => sel,
            o   => cycle
    );

end architecture;