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
    port(
        -- Fundamental signals
        clk : in std_ulogic;
        rst : in std_ulogic;
        en : in  std_ulogic;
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
        gpsmi_o : out std_ulogic_vector(GPSMI_WO-1 downto 0);
        gpsmi_i : in  std_ulogic_vector(GPSMI_WI-1 downto 0);

        -- UART
        rx : in  std_ulogic;
        tx : out std_ulogic;

        -- T3 Interface
        t3_x : out std_ulogic_vector(7 downto 0);
        t3_a : out std_ulogic_vector(7 downto 0);
        t3_b : out std_ulogic_vector(7 downto 0);
        t3_q : in  std_ulogic_vector(7 downto 0) := (others => '0');
        t3ps : in  std_ulogic;
        t3pm : out std_ulogic
    );

end entity asic_harness;

architecture rtl of asic_harness is
    signal ens : std_ulogic;

    -- UART Mux Interfaces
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
        
        signal rx_1_av  :  std_ulogic;
        signal rx_1_o   :  std_ulogic_vector(UWW-1 downto 0);
        signal rx_1_ack :  std_ulogic;
        signal tx_1_en  :  std_ulogic;
        signal tx_1_i   :  std_ulogic_vector(UWW-1 downto 0);
        signal tx_1_fin :  std_ulogic;
        signal tx_1_rdy :  std_ulogic;

    -- UART MMIO Interface
        signal ticks      : std_ulogic_vector(DIVW - 1 downto 0);
        signal uart_mmstp :  std_ulogic;
        signal uart_mustp :  std_ulogic;
        signal uart_mmmu  :  std_ulogic;
        signal uart_mmmo  :  std_ulogic_vector(WORDWIDTH-1 downto 0);
        signal uart_mmsu  :  std_ulogic_vector(1 downto 0);
        signal uart_mmmi  :  std_ulogic_vector(WORDWIDTH-1 downto 0);
        signal uart_mmmc  :  reg_array_t(0 to 2);
        signal uart_mmuc  :  std_ulogic;

    -- MMIO Interface
        signal mmoi    :  reg_array_t(0 to 2**MMIOD-1);
        signal mmoo    :  reg_array_t(0 to 2**MMIOD-1);
        signal muoi    :  std_ulogic_vector(2**MMIOD-1 downto 0);
        signal muoo    :  std_ulogic_vector(2**MMIOD-1 downto 0);
    
      

begin  
    -- Signal primitives
        ensync : entity work.sync2
            port map(
                clk => clk,
                rst => rst,
                i   => en,
                o   => ens
        );

    -- Register UART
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
                re_cmd  => re_cmd,
                re_addr => re_addr,
                re_i    => re_i,
                re_o    => re_o
        );

    -- UART Interfaces
        uartif : entity work.UartIf
            port map(
                clk    => clk,
                rst    => rst,
                ticks  => ticks,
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

        i_UARTMuxIf : entity work.UARTIfMuxIf
            port map(
                sel      => ens,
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
                rx_1_av  => rx_1_av,
                rx_1_o   => rx_1_o,
                rx_1_ack => rx_1_ack,
                tx_1_en  => tx_1_en,
                tx_1_i   => tx_1_i,
                tx_1_fin => tx_1_fin,
                tx_1_rdy => tx_1_rdy
        );



    i_toplevel : entity work.toplevel
        port map(
            clk     => clk,
            rst     => rst,
            en      => ens,
            o       => o,
            ten     => ten,
            doe     => doe,
            dmo     => dmo,
            dmi     => dmi,
            re_cmd  => re_cmd,
            re_addr => re_addr,
            re_i    => re_i,
            re_o    => re_o,
            mmoi    => mmoi,
            mmoo    => mmoo,
            muoi    => muoi,
            muoo    => muoo
    );
    
    -- MMIO
        -- UART
            mm_uart : entity work.MMuartIf
                port map(
                    clk      => clk,
                    rst      => rst,
                    rx_av    => rx_1_av,
                    rx_o     => rx_1_o,
                    rx_ack   => rx_1_ack,
                    ux_ticks => ticks,
                    tx_en    => tx_1_en,
                    tx_i     => tx_1_i,
                    tx_rdy   => tx_1_rdy,
                    tx_fin   => tx_1_fin,
                    mmstp    => uart_mmstp,
                    mustp    => uart_mustp,
                    mmmu     => uart_mmmu,
                    mmmo     => uart_mmmo,
                    mmsu     => uart_mmsu,
                    mmmi     => uart_mmmi,
                    mmmc     => uart_mmmc,
                    mmuc     => uart_mmuc
                );

            mmoi(MM_A_STP) <= uart_mmstp & "000" & x"0";
            muoi(MM_A_STP) <= uart_mustp or uart_mmsu(0);

            mmoi(MM_A_URX) <= uart_mmmi;
            muoi(MM_A_URX) <= uart_mmsu(1);

            uart_mmmo <= mmoo(MM_A_UTX);
            uart_mmmu <= muoo(MM_A_UTX);

            for i in 1 to MM_A_UXO'length-1 generate
                uart_mmmc(i-1) <= mmoo(MM_A_UXO(i));
            end generate;

            uart_mmuc <= or muoo(MM_A_UXO(1) to MM_A_UXO(1));



        -- T3
            t3if : entity work.T3HandshakeIf
                port map(
                    clk => clk,
                    rst => rst,
                    mx  => mmoo(MM_A_T3X),
                    ma  => mmoo(MM_A_T3A),
                    mb  => mmoo(MM_A_T3B),
                    mp  => muoo(MM_A_T3X),
                    mq  => mmoi(MM_A_T3Q),
                    mu  => muoi(MM_A_T3Q),
                    sx  => t3_x,
                    sa  => t3_a,
                    sb  => t3_b,
                    sq  => t3_q,
                    mh  => t3pm,
                    sh  => t3ps
            );
            
        -- GPSMI
            gpsmiif : entity work.GPSMIIf
                port map(
                    clk        => clk,
                    rst        => rst,
                    gpsmi_mm_i => mmoo(MM_A_GPSMIO(0) to MM_A_GPSMIO(MM_A_GPSMIO'length-1)),
                    gpsmi_mm_u => muoo(MM_A_GPSMIO(0) to MM_A_GPSMIO(MM_A_GPSMIO'length-1)),
                    gpsmi_mm_o => mmoi(MM_A_GPSMII(0) to MM_A_GPSMII(MM_A_GPSMII'length-1)),
                    gpsmi_mm_n => muoi(MM_A_GPSMII(0) to MM_A_GPSMII(MM_A_GPSMII'length-1)),
                    gpsmi_i    => gpsmi_i,
                    gpsmi_o    => gpsmi_o
            );
end architecture rtl;