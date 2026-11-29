----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	FPGA harness
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity fpga_harness is
    generic(
        CLK_HZ : natural := 27_000_000
    );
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

    signal i, inst :  std_ulogic;
    -- SRAM Access Arbitration
    signal ram_sel :  std_ulogic;

    -- Source SRAM
    signal ram_en   :  std_ulogic;
    signal ram_wren :  std_ulogic;
    signal ram_mask :  std_ulogic_vector(IBWIDTH-1 downto 0);
    signal ram_addr :  unsigned(INSTD-1 downto 0);
    signal ram_din  :  std_ulogic_vector(IBWIDTH-1 downto 0);
    signal ram_dout :  std_ulogic_vector(IBWIDTH-1 downto 0);
    
    signal pin_on : std_ulogic_vector(3 downto 0);
    signal pin_in : std_ulogic_vector(3 downto 0);
      
begin
    i_asic_harness : entity work.asic_harness
        port map(
            clk         => clk,
            rst         => rst,
            en          => eni,
            o           => o,
            tx          => tx,
            rx          => rx,
            ram_en      => ram_en,
            ram_wren    => ram_wren,
            ram_mask    => ram_mask,
            ram_addr    => ram_addr,
            ram_din     => ram_din,
            ram_dout    => ram_dout,
            pin_o       => pin_o,
            pin_i       => pin_in,
            instruction => i
    );

    mock_shift : entity work.n_shift1b
        generic map(
            DELAY => 5
        )
        port map(
            clk => clk,
            rst => rst,
            i   => i,
            o   => inst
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

    led <= not (ena & rsts & o & i & "0");
    ram_sel <= ena;

    pin_in <= not pin_i;

end architecture rtl;