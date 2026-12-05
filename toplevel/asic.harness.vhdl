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
        pin_i : in  std_ulogic_vector(MM_PINI_W-1 downto 0);

        -- T3 Interface
        t3_x : out std_ulogic_vector(7 downto 0);
        t3_a : out std_ulogic_vector(7 downto 0);
        t3_b : out std_ulogic_vector(7 downto 0);
        t3_q : in  std_ulogic_vector(7 downto 0) := (others => '0')
    );

end entity asic_harness;

architecture rtl of asic_harness is
    signal ens : std_ulogic_vector(1 downto 0);

    signal mm_i : reg_array_t(0 to 2**MMIOD-1);
    signal mm_o : reg_array_t(0 to 2**MMIOD-1) := (others => (others => '0'));        
    constant mm_d : std_ulogic_vector(2**MMIOD-1 downto 0)
                  --:= "0000 0000 0000 0111 0000 0000 0000 0001";
                  := x"0_0_0_7_0_0_0_1";

begin  
    ensync : entity work.sync2l
        generic map( W => 2)
        port map(
            clk => clk,
            rst => rst,
            i   => en,
            o   => ens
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
            re_cmd      => re_cmd,
            re_addr     => re_addr,
            re_i        => re_i,
            re_o        => re_o,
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