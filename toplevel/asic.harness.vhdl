----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	ASIC harness
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.sm_pkg.all;
use work.uart_pkg.all;
use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity asic_harness is
    generic(
        CLK_HZ : natural := 25_000_000
    );
    port(
        -- Fundamental signals
        clk : in std_ulogic;
        rst : in std_ulogic;
        en : in  std_ulogic_vector(1 downto 0);
        o  : out std_ulogic_vector(1 downto 0);
        
        -- Register bank external access
        re_cmd  : in std_ulogic_vector(1 downto 0);
        re_addr : in unsigned(WORDWIDTH-1 downto 0);
        re_i : in  std_ulogic_vector(WORDWIDTH-1 downto 0);
        re_o : out std_ulogic_vector(WORDWIDTH-1 downto 0);

        -- Memory Interface
        ten  : out std_ulogic;
        doe  : out std_ulogic_vector(SM_W - 1 downto 0);
        dmo  : out std_ulogic_vector(SM_W - 1 downto 0);
        dmi  : in std_ulogic_vector(SM_W - 1 downto 0);

        -- IOs
        pin_o : out std_ulogic_vector(MM_PINO_W-1 downto 0);
        pin_i : in  std_ulogic_vector(MM_PINI_W-1 downto 0);

        -- UART
        rx : in  std_ulogic;
        tx : out std_ulogic;

        -- T3 Interface
        t3_x : out std_ulogic_vector(7 downto 0);
        t3_a : out std_ulogic_vector(7 downto 0);
        t3_b : out std_ulogic_vector(7 downto 0);
        t3_q : in  std_ulogic_vector(7 downto 0) := (others => '0')
    );

end entity asic_harness;

architecture rtl of asic_harness is
    signal ens : std_ulogic_vector(1 downto 0);

    signal ri_cmd    :  std_ulogic_vector(1 downto 0);
    signal ri_addr   :  unsigned(WORDWIDTH-1 downto 0);
    signal ri_i      :  std_ulogic_vector(WORDWIDTH-1 downto 0);
    signal ri_o      :  std_ulogic_vector(WORDWIDTH-1 downto 0);
    signal ru_cmd  :  std_ulogic_vector(1 downto 0);
    signal ru_addr :  unsigned(WORDWIDTH-1 downto 0);
    signal ru_i    :  std_ulogic_vector(WORDWIDTH-1 downto 0);
    signal ru_o    :  std_ulogic_vector(WORDWIDTH-1 downto 0);

    signal rx_av    :  std_ulogic;
    signal rx_o     :  std_ulogic_vector(UWW-1 downto 0);
    signal rx_ack   :  std_ulogic;
    signal tx_en    :  std_ulogic;
    signal tx_i     :  std_ulogic_vector(UWW-1 downto 0);
    signal tx_fin   :  std_ulogic;
    signal tx_rdy   :  std_ulogic;
    signal rx_0_av  :  std_ulogic;
    signal rx_0_o   :  std_ulogic_vector(UWW-1 downto 0);
    signal rx_0_ack :  std_ulogic;
    signal tx_0_en  :  std_ulogic;
    signal tx_0_i   :  std_ulogic_vector(UWW-1 downto 0);
    signal tx_0_fin :  std_ulogic;
    signal tx_0_rdy :  std_ulogic;
    

    signal mm_i : reg_array_t(0 to 2**MMIOD-1);
    signal mm_o : reg_array_t(0 to 2**MMIOD-1) := (others => (others => '0'));        
    constant mm_d : std_ulogic_vector(2**MMIOD-1 downto 0)
                  --:= "0000 0000 0000 0111 0000 0011 0000 0001";
                  := x"0_0_0_7_0_3_0_1";

begin  
    ensync : entity work.sync2w
        generic map( W => 2)
        port map(
            clk => clk,
            rst => rst,
            i   => en,
            o   => ens
    );
    
    i_RegBankMuxIf : entity work.RegBankMuxIf
        port map(
            sel        => ens(1),
            reg_cmd    => ri_cmd,
            reg_addr   => ri_addr,
            reg_i      => ri_i,
            reg_o      => ri_o,
            reg_0_cmd  => re_cmd,
            reg_0_addr => re_addr,
            reg_0_i    => re_i,
            reg_0_o    => re_o,
            reg_1_cmd  => ru_cmd,
            reg_1_addr => ru_addr,
            reg_1_i    => ru_i,
            reg_1_o    => ru_o
    );

    i_RegisterUARTIf : entity work.RegisterUARTIf
        port map(
            clk     => clk,
            rst     => rst,
            rx_av   => rx_0_av,
            rx_o    => rx_0_o,
            rx_ack  => rx_0_ack,
            tx_en   => tx_0_en,
            tx_i    => tx_0_i,
            tx_rdy  => tx_0_rdy,
            re_cmd  => ru_cmd,
            re_addr => ru_addr,
            re_i    => ru_i,
            re_o    => ru_o
    );

    i_UART2MMIOMuxIf : entity work.UART2MMIOMuxIf
        port map(
            clk      => clk,
            rst      => rst,
            sel      => ens(0),
            rx_av    => rx_av,
            rx_o     => rx_o,
            rx_ack   => rx_ack,
            tx_en    => tx_en,
            tx_i     => tx_i,
            tx_fin   => tx_fin,
            tx_rdy   => tx_rdy,
            rx_0_av  => rx_0_av,
            rx_0_o   => rx_0_o,
            rx_0_ack => rx_0_ack,
            tx_0_en  => tx_0_en,
            tx_0_i   => tx_0_i,
            tx_0_fin => tx_0_fin,
            tx_0_rdy => tx_0_rdy,
            cmd_1    => mm_o(8),
            sta_1    => mm_i(10),
            rx_1     => mm_i(11),
            tx_1     => mm_o(9)
    );

    i_UartIf : entity work.UartIf
        generic map(
            CLK_HZ => CLK_HZ,
            BAUD   => 115200
        )
        port map(
            clk    => clk,
            rst    => rst,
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



    i_toplevel : entity work.toplevel
        port map(
            clk         => clk,
            rst         => rst,
            en          => ens(0),
            o           => o,
            ten         => ten,
            doe         => doe,
            dmo         => dmo,
            dmi         => dmi,
            re_cmd      => ri_cmd,
            re_addr     => ri_addr,
            re_i        => ri_i,
            re_o        => ri_o,
            mm_i        => mm_i,
            mm_o        => mm_o,
            mm_d        => mm_d
        );
    -- MMIO
        pin_o <= mm_o(0)(MM_PINO_W-1 downto 0);
        mm_i(1) <= pin_i & padding((WORDWIDTH-MM_PINI_W)-1 downto 0);

        t3_x <= mm_o(16);
        t3_a <= mm_o(17);
        t3_b <= mm_o(18);
        mm_i(19) <= t3_q;

end architecture rtl;