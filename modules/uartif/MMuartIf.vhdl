----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	Memory Mapped UART Interface
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.uart_pkg.all;
use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity MMuartIf is
    port (
        clk : in std_ulogic;
        rst : in std_ulogic;

        -- UART Application interface
        rx_av  : in  std_ulogic;
        rx_o   : in  std_ulogic_vector(UWW - 1 downto 0);
        rx_ack : out std_ulogic;

        ux_ticks : out std_ulogic_vector(DIVW-1 downto 0);

        tx_en  : out std_ulogic;
        tx_i   : out std_ulogic_vector(UWW-1 downto 0);
        tx_rdy : in  std_ulogic;
        tx_fin : in  std_ulogic;

        -- MMIO Interface
        mmstp : out std_ulogic_vector(1 downto 0);
        mustp : out std_ulogic;

        mmmu : in std_ulogic;
        mmmo : in std_ulogic_vector(WORDWIDTH-1 downto 0);

        mmsu : out std_ulogic;
        mmmi : out std_ulogic_vector(WORDWIDTH-1 downto 0);
        msui : in std_ulogic;

        mmmc : in reg_array_t(0 to 2);
        mmuc : in std_ulogic
        
    );
end entity MMuartIf;

architecture rtl of MMuartIf is
    signal txu, rxu : std_ulogic;
begin
    txrdyedge : entity work.edger
        generic map(
            polarity => "dual"
        )
        port map(
            clk => clk,
            rst => rst,
            i   => rx_av,
            o   => rxu
    );

    rxavedge : entity work.edger
        generic map(
            polarity => "rising"
        )
        port map(
            clk => clk,
            rst => rst,
            i   => tx_rdy,
            o   => txu
    );

    cfgff : process(rst, clk)
    begin
        if rst = '1' then
            ux_ticks <= std_ulogic_vector(to_unsigned(234, DIVW));
        elsif rising_edge(clk) then
            if mmuc = '1' then
                ux_ticks <= mmmc(0) & mmmc(1) & mmmc(2);
            end if;
        end if;
    end process cfgff;

    rx_ack <= msui;
    mmmi <= rx_o;

    mmstp <= tx_rdy & rx_av;
    mustp <= txu or tx_fin or rxu;

    tx_en <= mmmu;
    tx_i <= mmmo;

    mmsu <= rxu;
end architecture rtl;