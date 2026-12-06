----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	FPGA harness
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.sm_pkg.all;
use work.core_pkg.all;
use work.uart_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity fpga_harness is
    generic(
        AW : natural := 8
    );
    port(
        -- Fundamental signals
        clk : in std_ulogic;
        rst : in std_ulogic;
        en  : in std_ulogic;
        sel : in std_ulogic;

        -- UART
        rx : in  std_ulogic;
        tx : out std_ulogic;

        -- FPGA LED
        led : out std_ulogic_vector(5 downto 0);

        -- FPGA IO
        pin_o : out std_ulogic_vector(3 downto 0);
        pin_i : in  std_ulogic_vector(3 downto 0)
    );

end entity fpga_harness;

architecture rtl of fpga_harness is
    signal o, eni : std_ulogic_vector(1 downto 0);
    signal rst_n, ena, sel_n, sel_s  :  std_ulogic;

    -- SRAM Signals
        -- Source SRAM
            signal ram_sel  :  std_ulogic;
            signal ram_en   :  std_ulogic;
            signal ram_wren :  std_ulogic;
            signal ram_addr :  unsigned(AW-1 downto 0);
            signal ram_din  :  std_ulogic_vector(IBWIDTH-1 downto 0);
            signal ram_dout :  std_ulogic_vector(IBWIDTH-1 downto 0);

        -- Toplevel SRAM Access
            signal ram_a_en   :  std_ulogic;
            signal ram_a_wren :  std_ulogic;
            signal ram_a_addr :  unsigned(AW-1 downto 0);
            signal ram_a_din  :  std_ulogic_vector(IBWIDTH-1 downto 0);
            signal ram_a_dout :  std_ulogic_vector(IBWIDTH-1 downto 0);

        -- Host Serial Communication SRAM Access
            signal hsc_ram_en   :  std_ulogic;
            signal hsc_ram_wren :  std_ulogic;
            signal hsc_ram_addr :  unsigned(AW-1 downto 0);
            signal hsc_ram_din  :  std_ulogic_vector(IBWIDTH-1 downto 0);
            signal hsc_ram_dout :  std_ulogic_vector(IBWIDTH-1 downto 0);
    
    -- MMIO GPIO
        signal pin_on : std_ulogic_vector(MM_PINO_W-1 downto 0);
        signal pin_in : std_ulogic_vector(MM_PINI_W-1 downto 0);

    -- Serial memory signals
        -- Memory Interface
            signal ten :  std_ulogic;
            signal dmo :  std_ulogic_vector(SM_W-1 downto 0);
            signal dmi :  std_ulogic_vector(SM_W-1 downto 0);
                signal doem :  std_ulogic_vector(SM_W-1 downto 0);
                signal does :  std_ulogic_vector(SM_W-1 downto 0);

        -- Request Application Interface
            signal req_en  :  std_ulogic;
            signal req_ad  :  std_ulogic_vector(SM_AW-1 downto 0);
            signal req_ack :  std_ulogic_vector(1 downto 0);
            signal req_ins :  std_ulogic_vector(SM_DW-1 downto 0);

    -- Register Bank signals
        signal re_cmd      :  std_ulogic_vector(1 downto 0);
        signal re_addr     :  unsigned(WORDWIDTH-1 downto 0);
        signal re_i        :  std_ulogic_vector(WORDWIDTH-1 downto 0);
        signal re_o        :  std_ulogic_vector(WORDWIDTH-1 downto 0);

    -- UART Interface signals
        signal rx_av  : std_ulogic;
        signal rx_o   : std_ulogic_vector(UWW-1 downto 0);
        signal rx_ack : std_ulogic;

        signal tx_en  : std_ulogic;
        signal tx_i   : std_ulogic_vector(UWW-1 downto 0);
        signal tx_fin : std_ulogic;
        signal tx_rdy : std_ulogic;
    
    -- UART Mux Signals
        signal rx_0 :  std_ulogic;
        signal tx_0 :  std_ulogic;
        signal rx_1 :  std_ulogic;
        signal tx_1 :  std_ulogic;
        
      
begin
    -- Signal primitives
        selsync : entity work.sync2
            port map(
                clk => clk,
                rst => rst,
                i   => sel_n,
                o   => sel_s
        ); sel_n <= not sel;

    -- sPUdx
        i_asic_harness : entity work.asic_harness
            generic map (CLK_HZ => 27_000_000)
            port map(
                clk         => clk,
                rst         => rst_n,
                en          => eni,
                o           => o,
                re_cmd      => (others => '0'),
                re_addr     => (others => '0'),
                re_i        => (others => '0'),
                re_o        => open,
                ten         => ten,
                doe         => doem,
                dmo         => dmo,
                dmi         => dmi,
                pin_o       => pin_on,
                pin_i       => pin_in,
                rx          => rx_1,
                tx          => tx_1
            );

    -- UART If
        i_HostMemoryUARTIf : entity work.HostMemoryUARTIf
            generic map(
                AW    => AW,
                CW    => 5,
                RBUFD => 8,
                TBUFD => 8
            )
            port map(
                clk      => clk,
                rst      => rst_n,
                rx_av    => rx_av,
                rx_o     => rx_o,
                rx_ack   => rx_ack,
                tx_en    => tx_en,
                tx_i     => tx_i,
                tx_rdy   => tx_rdy,
                tx_fin   => tx_fin,
                ram_en   => hsc_ram_en,
                ram_wren => hsc_ram_wren,
                ram_addr => hsc_ram_addr,
                ram_din  => hsc_ram_din,
                ram_dout => hsc_ram_dout
            );

        i_UartIf : entity work.UartIf
            generic map(
                CLK_HZ => 27_000_000,
                BAUD   => 115200
            )
            port map(
                clk    => clk,
                rst    => rst_n,
                rx     => rx_0,
                tx     => tx_0,
                rx_av  => rx_av,
                rx_o   => rx_o,
                rx_ack => rx_ack,
                tx_en  => tx_en,
                tx_i   => tx_i,
                tx_fin => tx_fin,
                tx_rdy => tx_rdy
            );
        
        i_UartMuxIf : entity work.UartMuxIf
            port map(
                sel  => sel_s,
                rx   => rx,
                tx   => tx,
                rx_0 => rx_0,
                tx_0 => tx_0,
                rx_1 => rx_1,
                tx_1 => tx_1
            );
        

    -- Serial Memory Interfaces
        i_SerialMemorySlaveIf : entity work.SerialMemorySlaveIf
            port map(
                clk     => clk,
                rst     => rst_n,
                ten     => ten,
                doe     => does,
                dso     => dmi,
                dsi     => dmo,
                req_en  => req_en,
                req_ad  => req_ad,
                req_ack => req_ack,
                req_ins => req_ins
            );

        i_SramMemoryIf : entity work.SramMemoryIf
            generic map(
                AW => AW
            )
            port map(
                clk      => clk,
                rst      => rst_n,
                req_en   => req_en,
                req_ad   => req_ad,
                req_ack  => req_ack,
                req_ins  => req_ins,
                ram_en   => ram_a_en,
                ram_wren => ram_a_wren,
                ram_addr => ram_a_addr,
                ram_din  => ram_a_din,
                ram_dout => ram_a_dout
            );

    -- SRAM Entities
        sram_muxif : entity work.SRAMMuxIf
            generic map(
                AW => AW
            )
            port map(
                sel        => ram_sel,
                ram_en     => ram_en,
                ram_wren   => ram_wren,
                ram_addr   => ram_addr,
                ram_din    => ram_din,
                ram_dout   => ram_dout,
                ram_0_en   => hsc_ram_en,
                ram_0_wren => hsc_ram_wren,
                ram_0_addr => hsc_ram_addr,
                ram_0_din  => hsc_ram_din,
                ram_0_dout => hsc_ram_dout,
                ram_1_en   => ram_a_en,
                ram_1_wren => ram_a_wren,
                ram_1_addr => ram_a_addr,
                ram_1_din  => ram_a_din,
                ram_1_dout => ram_a_dout
            );  
        
        i_ext_sram : entity work.ext_sram
            generic map(
                WORDWIDTH => IBWIDTH,
                WORDDEPTH => AW
            )
            port map(
                clk  => clk,
                en   => ram_en,
                wren => ram_wren,
                addr => ram_addr,
                din  => ram_din,
                dout => ram_dout
            );

    -- FPGA Controls interface
        i_FPGAControlsIf : entity work.FPGAControlsIf
            port map(
                clk   => clk,
                rst_i => rst,
                ena_i => en,
                rst   => rst_n,
                ena   => ena
        );
 

    -- Combinatorial logic
        led <= not (ena & rst_n & o & "00");

        ram_sel <= ena;

        eni <= sel_s & ena;
        pin_in <= not pin_i & padding(WORDWIDTH-MM_PINI_W-1 downto 0);
        pin_o <= not pin_on(3 downto 0);

end architecture rtl;