----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	ASIC harness
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.sm_pkg.all;
use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity asic_harness is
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
        pin_i : in  std_ulogic_vector(MM_PINI_W-1 downto 0)
    );

end entity asic_harness;

architecture rtl of asic_harness is
    signal mm_i : reg_array_t(0 to 2**MMIOD-1);
    signal mm_o : reg_array_t(0 to 2**MMIOD-1) := (others => (others => '0'));

begin  
    i_toplevel : entity work.toplevel
        port map(
            clk         => clk,
            rst         => rst,
            en          => en(0),
            o           => o,
            ten         => ten,
            doe         => doe,
            dmo         => dmo,
            dmi         => dmi,
            re_cmd      => re_cmd,
            re_addr     => re_addr,
            re_i        => re_i,
            re_o        => re_o,
            mm_i        => mm_i,
            mm_o        => mm_o
        );
    -- MMIO
        pin_o <= mm_o(0)(MM_PINO_W-1 downto 0);
        mm_i(1) <= pin_i & padding((WORDWIDTH-MM_PINI_W)-1 downto 0);

end architecture rtl;