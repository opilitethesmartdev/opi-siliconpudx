----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	SRAM to Serial Memory Interface
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.sm_pkg.all;
use work.core_pkg.all;
use work.instruction_pkg.all;

entity SramMemoryIf is
    generic(
        AW : natural := 8
    );
    port (
        clk : in std_ulogic;
        rst : in std_ulogic;

        -- Serial Memory Slave Application Interface
        req_en : in std_ulogic;
        req_ad : in std_ulogic_vector(SM_AW-1 downto 0);

        req_ack : out std_ulogic_vector(1 downto 0); -- data available [now][late]
        req_ins : out std_ulogic_vector(SM_DW-1 downto 0);
              
        -- SRAM Interface
        ram_en   : out std_ulogic;
        ram_wren : out std_ulogic;
        ram_addr : out unsigned(AW - 1 downto 0);
        ram_din  : out std_ulogic_vector(SM_DW - 1 downto 0);
        ram_dout : in std_ulogic_vector(SM_DW - 1 downto 0)
    );
end entity SramMemoryIf;

architecture rtl of SramMemoryIf is
    signal req_d : std_ulogic;
begin
    reqedge : entity work.edger
        generic map(
            polarity => "rising"
        )
        port map(
            clk => clk,
            rst => rst,
            i   => req_en,
            o   => ram_en
    );
    ram_addr <= unsigned(req_ad(AW-1 downto 0));

    reqshift : entity work.n_shift1b
        generic map(
            DELAY => 1
        )
        port map(
            clk => clk,
            rst => rst,
            i   => req_en,
            o   => req_d
    );

    req_ack <= req_d & '0';

    req_ins <= ram_dout;
end architecture rtl;