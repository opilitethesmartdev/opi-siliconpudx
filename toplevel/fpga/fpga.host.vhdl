----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	FPGA Host Entity
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.sm_pkg.all;
use work.uart_pkg.all;

entity fpga_host is
    port (
        clk : in std_ulogic;
        rst : in std_ulogic;
        en  : in std_ulogic;

        -- Memory Interface
        ten  : in  std_ulogic;
        dmo  : in  std_ulogic_vector(SM_W - 1 downto 0);
        doe  : out std_ulogic_vector(SM_W - 1 downto 0);
        dmi  : out std_ulogic_vector(SM_W - 1 downto 0);

        -- UART
        rx : in  std_ulogic;
        tx : out std_ulogic
    );
end entity fpga_host;

architecture rtl of fpga_host is
    constant WORDDEPTH : natural := 8;
    constant WORDWIDTH : natural := 24;

    signal req_en  :  std_ulogic;
    signal req_ad  :  std_ulogic_vector(SM_AW-1 downto 0);
    signal req_ack :  std_ulogic;
    signal req_ins :  std_ulogic_vector(SM_DW-1 downto 0);

    signal ram_en   :  std_ulogic;
    signal ram_wren :  std_ulogic;
    signal ram_addr :  unsigned(WORDDEPTH-1 downto 0);
    signal ram_din  :  std_ulogic_vector(WORDWIDTH-1 downto 0);
    signal ram_dout :  std_ulogic_vector(WORDWIDTH-1 downto 0);
    signal ram_0_en   :  std_ulogic;
    signal ram_0_wren :  std_ulogic;
    signal ram_0_addr :  unsigned(WORDDEPTH-1 downto 0);
    signal ram_0_din  :  std_ulogic_vector(WORDWIDTH-1 downto 0);
    signal ram_0_dout :  std_ulogic_vector(WORDWIDTH-1 downto 0);
    signal ram_1_en   :  std_ulogic;
    signal ram_1_wren :  std_ulogic;
    signal ram_1_addr :  unsigned(WORDDEPTH-1 downto 0);
    signal ram_1_din  :  std_ulogic_vector(WORDWIDTH-1 downto 0);
    signal ram_1_dout :  std_ulogic_vector(WORDWIDTH-1 downto 0);

    signal rx_av  :  std_ulogic;
    signal rx_o   :  std_ulogic_vector(UWW-1 downto 0);
    signal rx_ack :  std_ulogic;
    signal tx_en  :  std_ulogic;
    signal tx_i   :  std_ulogic_vector(UWW-1 downto 0);
    signal tx_fin :  std_ulogic;
    signal tx_rdy :  std_ulogic;

begin
    -- Serial Memory If
        smsif : entity work.SerialMemorySlaveIf
            port map(
                clk     => clk,
                rst     => rst,
                ten     => ten,
                doe     => doe,
                dso     => dmi,
                dsi     => dmo,
                req_en  => req_en,
                req_ad  => req_ad,
                req_ack => req_ack,
                req_ins => req_ins
        );

        smemif : entity work.SramMemoryIf
            port map(
                clk      => clk,
                rst      => rst,
                req_en   => req_en,
                req_ad   => req_ad,
                req_ack  => req_ack,
                req_ins  => req_ins,
                ram_en   => ram_1_en,
                ram_wren => ram_1_wren,
                ram_addr => ram_1_addr,
                ram_din  => ram_1_din,
                ram_dout => ram_1_dout
        );
    -- SRAM Entities
        sram : entity work.ext_sram
            generic map(
                WORDWIDTH => WORDWIDTH,
                WORDDEPTH => WORDDEPTH
            )
            port map(
                clk  => clk,
                en   => ram_en,
                wren => ram_wren,
                addr => ram_addr,
                din  => ram_din,
                dout => ram_dout
            );
    
        mux : entity work.SRAM_MuxIf
            generic map(
                AW => WORDDEPTH
            )
            port map(
                sel        => en,
                ram_en     => ram_en,
                ram_wren   => ram_wren,
                ram_addr   => ram_addr,
                ram_din    => ram_din,
                ram_dout   => ram_dout,
                ram_0_en   => ram_0_en,
                ram_0_wren => ram_0_wren,
                ram_0_addr => ram_0_addr,
                ram_0_din  => ram_0_din,
                ram_0_dout => ram_0_dout,
                ram_1_en   => ram_1_en,
                ram_1_wren => ram_1_wren,
                ram_1_addr => ram_1_addr,
                ram_1_din  => ram_1_din,
                ram_1_dout => ram_1_dout
        );
    -- Host UART If
        hostif : entity work.HostMemoryUARTIf
            generic map(
                AW    => WORDDEPTH,
                CW    => 5,
                RBUFD => 8,
                TBUFD => 8
            )
            port map(
                clk      => clk,
                rst      => rst,
                rx_av    => rx_av,
                rx_o     => rx_o,
                rx_ack   => rx_ack,
                tx_en    => tx_en,
                tx_i     => tx_i,
                tx_rdy   => tx_rdy,
                tx_fin   => tx_fin,
                ram_en   => ram_0_en,
                ram_wren => ram_0_wren,
                ram_addr => ram_0_addr,
                ram_din  => ram_0_din,
                ram_dout => ram_0_dout
            );

        uartif : entity work.UartIf
            port map(
                clk    => clk,
                rst    => rst,
                ticks  => std_ulogic_vector(to_unsigned(234, DIVW)),
                rx     => rx,
                tx     => tx,
                rx_av  => rx_av,
                rx_o   => rx_o,
                rx_ack => rx_ack,
                tx_en  => tx_en,
                tx_i   => tx_i,
                tx_fin => tx_fin,
                tx_rdy => tx_rdy
            );
                


end architecture rtl;
