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
use work.register_pkg.all;
use work.instruction_pkg.all;

entity fpga_harness is
    port(
        -- Fundamental signals
        clk : in std_ulogic;
        rst : in std_ulogic;
        en : in  std_ulogic;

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
    signal o   : std_ulogic_vector(1 downto 0);
    signal eni : std_ulogic_vector(1 downto 0);

    signal rst_n, rsts  :  std_ulogic;
    signal ena, enfe :  std_ulogic;

    -- Source SRAM
    signal ram_sel  :  std_ulogic;
    signal ram_en   :  std_ulogic;
    signal ram_wren :  std_ulogic;
    signal ram_mask :  std_ulogic_vector(IBWIDTH-1 downto 0);
    signal ram_addr :  unsigned(INSTD-1 downto 0);
    signal ram_din  :  std_ulogic_vector(IBWIDTH-1 downto 0);
    signal ram_dout :  std_ulogic_vector(IBWIDTH-1 downto 0);

    -- Toplevel SRAM Access
    signal ram_a_en   :  std_ulogic;
    signal ram_a_wren :  std_ulogic;
    signal ram_a_mask :  std_ulogic_vector(IBWIDTH-1 downto 0);
    signal ram_a_addr :  unsigned(INSTD-1 downto 0);
    signal ram_a_din  :  std_ulogic_vector(IBWIDTH-1 downto 0);
    signal ram_a_dout :  std_ulogic_vector(IBWIDTH-1 downto 0);

    -- Host Serial Converter SRAM Access
    signal hsc_ram_en   :  std_ulogic;
    signal hsc_ram_wren :  std_ulogic;
    signal hsc_ram_mask :  std_ulogic_vector(IBWIDTH-1 downto 0);
    signal hsc_ram_addr :  unsigned(INSTD-1 downto 0);
    signal hsc_ram_din  :  std_ulogic_vector(IBWIDTH-1 downto 0);
    signal hsc_ram_dout :  std_ulogic_vector(IBWIDTH-1 downto 0);
    
    -- MMIO GPIO
    signal pin_on : std_ulogic_vector(MM_PINO_W-1 downto 0);
    signal pin_in : std_ulogic_vector(MM_PINI_W-1 downto 0);

    -- Memory Interface
    signal ten :  std_ulogic;
    signal dmo :  std_ulogic_vector(SM_W-1 downto 0);
    signal dmi :  std_ulogic_vector(SM_W-1 downto 0);
        signal doem :  std_ulogic_vector(SM_W-1 downto 0);
        signal does :  std_ulogic_vector(SM_W-1 downto 0);

    signal re_cmd      :  std_ulogic_vector(1 downto 0);
    signal re_addr     :  unsigned(WORDWIDTH-1 downto 0);
    signal re_i        :  std_ulogic_vector(WORDWIDTH-1 downto 0);
    signal re_o        :  std_ulogic_vector(WORDWIDTH-1 downto 0);
      
begin
    i_asic_harness : entity work.asic_harness
        port map(
            clk         => clk,
            rst         => rst_n,
            en          => eni,
            o           => o,
            re_cmd      => re_cmd,
            re_addr     => re_addr,
            re_i        => re_i,
            re_o        => re_o,
            ten         => ten,
            doe         => doem,
            dmo         => dmo,
            dmi         => dmi,
            pin_o       => pin_on,
            pin_i       => pin_in
        );

    i_SerialMemorySlaveIf : entity work.SerialMemorySlaveIf
        port map(
            clk      => clk,
            rst      => rst,
            ten      => ten,
            doe      => does,
            dso      => dmi,
            dsi      => dmo,
            ram_en   => ram_a_en,
            ram_wren => ram_a_wren,
            ram_mask => ram_a_mask,
            ram_addr => ram_a_addr,
            ram_din  => ram_a_din,
            ram_dout => ram_a_dout
        );

    --i_HostUARTIf : entity work.HostUARTIf
    --    generic map(
    --        CLK_HZ => 27_000_000,
    --        BAUD   => 115200
    --    )
    --    port map(
    --        clk      => clk,
    --        rst      => rst,
    --        rx       => rx,
    --        tx       => tx,
    --        ram_en   => hsc_ram_en,
    --        ram_wren => hsc_ram_wren,
    --        ram_mask => hsc_ram_mask,
    --        ram_addr => hsc_ram_addr,
    --        ram_din  => hsc_ram_din,
    --        ram_dout => hsc_ram_dout,
    --        re_cmd   => re_cmd,
    --        re_addr  => re_addr,
    --        re_i     => re_i,
    --        re_o     => re_o
    --    );

    -- SRAM Entities
        sram_muxif : entity work.SRAMMuxIf
            port map(
                sel        => ram_sel,
                ram_en     => ram_en,
                ram_wren   => ram_wren,
                ram_mask   => ram_mask,
                ram_addr   => ram_addr,
                ram_din    => ram_din,
                ram_dout   => ram_dout,
                ram_0_en   => hsc_ram_en,
                ram_0_wren => hsc_ram_wren,
                ram_0_mask => hsc_ram_mask,
                ram_0_addr => hsc_ram_addr,
                ram_0_din  => hsc_ram_din,
                ram_0_dout => hsc_ram_dout,
                ram_1_en   => ram_a_en,
                ram_1_wren => ram_a_wren,
                ram_1_mask => ram_a_mask,
                ram_1_addr => ram_a_addr,
                ram_1_din  => ram_a_din,
                ram_1_dout => ram_a_dout
            );  
        
        i_ext_sram : entity work.ext_sram
            generic map(
                WORDWIDTH => IBWIDTH,
                WORDDEPTH => INSTD
            )
            port map(
                clk  => clk,
                en   => ram_en,
                wren => ram_wren,
                mask => ram_mask,
                addr => ram_addr,
                din  => ram_din,
                dout => ram_dout
            );

    rst_n <= not rst;

    rsths : entity work.rst_sync
        port map(
            clk => clk,
            ri  => rst_n,
            ro  => rsts
        );

    en_edge : entity work.edger
        generic map(
            polarity => "falling"
        )
        port map(
            clk => clk,
            rst => rsts,
            i   => en,
            o   => enfe
        );
    enff : entity work.t_ffr
        port map(
            clk => clk,
            rst => rsts,
            i   => enfe,
            o   => ena
        );    

    led <= not (ena & rsts & o & "00");

    ram_sel <= ena;

    eni <= '0' & ena;
    pin_in <= not pin_i & padding(WORDWIDTH-MM_PINI_W-1 downto 0);
    pin_o <= not pin_on(3 downto 0);

end architecture rtl;