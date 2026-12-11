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
        mmstp : out std_ulogic;
        mustp : out std_ulogic;

        mmmu : in std_ulogic;
        mmmo : in std_ulogic_vector(WORDWIDTH-1 downto 0);

        mmsu : out std_ulogic_vector(1 downto 0); --[rxav][txfn]
        mmmi : out std_ulogic_vector(WORDWIDTH-1 downto 0);
        msui : in std_ulogic;

        mmmc : in reg_array_t(0 to 2);
        mmuc : in std_ulogic
        
    );
end entity MMuartIf;

architecture rtl of MMuartIf is
    signal tx_rdy_u : std_ulogic;
    signal rxu : std_ulogic;
begin
    rxav_dl : process(rst, clk) begin
        if rst = '1' then           rxu <= '0';
        elsif rising_edge(clk) then rxu <= msui;
        end if;
    end process rxav_dl;

    rdyedge : entity work.edger
        generic map(
            polarity => "dual"
        )
        port map(
            clk => clk,
            rst => rst,
            i   => tx_rdy,
            o   => tx_rdy_u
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
    mmsu(1) <= rx_av or rxu;
    mmmi <= rx_o;

    mmstp <= tx_rdy;
    mustp <= tx_rdy_u;

    tx_en <= mmmu;
    tx_i <= mmmo;

    mmsu(0) <= tx_fin;
end architecture rtl;