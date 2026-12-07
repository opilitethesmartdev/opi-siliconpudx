----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	FPGA register test harness
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.sm_pkg.all;
use work.uart_pkg.all;
use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity fpga_regtest is
    generic(
        CLK_HZ : natural := 27_000_000;
        BAUD   : natural := 115200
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
end entity fpga_regtest;

architecture rtl of fpga_regtest is
    signal re_cmd  : std_ulogic_vector(1 downto 0);
    signal re_addr : unsigned(WORDWIDTH-1 downto 0);
    signal re_i    : std_ulogic_vector(WORDWIDTH-1 downto 0);
    signal re_o    : std_ulogic_vector(WORDWIDTH-1 downto 0);

    signal rx_av  : std_ulogic;
    signal rx_o   : std_ulogic_vector(UWW-1 downto 0);
    signal rx_ack : std_ulogic;
    signal tx_en  : std_ulogic;
    signal tx_i   : std_ulogic_vector(UWW-1 downto 0);
    signal tx_fin : std_ulogic;
    signal tx_rdy : std_ulogic;

    signal rst_n, en : std_ulogic;
    
    signal mm_o : reg_array_t(0 to 2**MMIOD-1) := (others => (others => '0'));   

begin
    i_FPGAControlsIf : entity work.FPGAControlsIf
        port map(
            clk   => clk,
            rst_i => rst,
            ena_i => ena,
            rst   => rst_n,
            ena   => en
    );


    i_RegisterBank : entity work.RegisterBank
        port map(
            clk    => clk,
            rst    => rst_n,
            cmd    => re_cmd,
            addr   => re_addr,
            din    => re_i,
            dout   => re_o,
            rd_a   => '0',
            rd_b   => '0',
            addr_a => (others => '0'),
            addr_b => (others => '0'),
            dout_a => open,
            dout_b => open,
            mm_i   => (others => (others => '0')),
            mm_o   => mm_o,
            mm_d   => x"0_0_0_0_0_0_0_1",
            mm_r   => (others => '0')
    );

    i_RegisterUARTIf : entity work.RegisterUARTIf
        port map(
            clk     => clk,
            rst     => rst_n,
            rx_av   => rx_av,
            rx_o    => rx_o,
            rx_ack  => rx_ack,
            tx_en   => tx_en,
            tx_i    => tx_i,
            tx_rdy  => tx_rdy,
            re_cmd  => re_cmd,
            re_addr => re_addr,
            re_i    => re_i,
            re_o    => re_o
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

    led <= not(en & mm_o(0)(4 downto 0));
end architecture rtl;