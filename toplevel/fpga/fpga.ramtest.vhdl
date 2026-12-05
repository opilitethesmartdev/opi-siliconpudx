----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	FPGA SRAM test harness
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.sm_pkg.all;
use work.uart_pkg.all;
use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity fpga_ramtest is
    generic(
        CLK_HZ : natural := 27_000_000;
        BAUD   : natural := 115200;
        WORDDEPTH : natural := 8
    );
    port (
        clk : in std_ulogic;
        rst : in std_ulogic;
        ena : in std_ulogic;
        
        -- UART Interface
        rx: in  std_ulogic;
        tx: out std_ulogic;

        -- FPGA LED
        led : out std_ulogic_vector(5 downto 0)
    );
end entity fpga_ramtest;

architecture rtl of fpga_ramtest is
    signal rx_av  : std_ulogic;
    signal rx_o   : std_ulogic_vector(UWW-1 downto 0);
    signal rx_ack : std_ulogic;
    signal tx_en  : std_ulogic;
    signal tx_i   : std_ulogic_vector(UWW-1 downto 0);
    signal tx_fin : std_ulogic;
    signal tx_rdy : std_ulogic;

    signal ram_en   :  std_ulogic;
    signal ram_wren :  std_ulogic;
    signal ram_addr :  unsigned(WORDDEPTH-1 downto 0);
    signal ram_din  :  std_ulogic_vector(WORDWIDTH-1 downto 0);
    signal ram_dout :  std_ulogic_vector(WORDWIDTH-1 downto 0);

    signal rst_n, en : std_ulogic; 

begin
    i_FPGAControlsIf : entity work.FPGAControlsIf
        port map(
            clk   => clk,
            rst_i => rst,
            ena_i => ena,
            rst   => rst_n,
            ena   => en
    );

    i_ext_sram : entity work.ext_sram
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


    i_HostMemoryUARTIf : entity work.HostMemoryUARTIf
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
            ram_en   => ram_en,
            ram_wren => ram_wren,
            ram_addr => ram_addr,
            ram_din  => ram_din,
            ram_dout => ram_dout
    );

    i_UartIf : entity work.UartIf
        generic map(
            CLK_HZ => CLK_HZ,
            BAUD   => BAUD
        )
        port map(
            clk    => clk,
            rst    => rst_n,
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

    led <= not(en & "0000" & rst_n);
end architecture rtl;