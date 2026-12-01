----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	Serial source Instruction Interface
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.sm_pkg.all;
use work.core_pkg.all;
use work.instruction_pkg.all;

entity SerialInstructionIf is
    port (
        clk : in std_ulogic;
        rst : in std_ulogic;

        -- Memory Interface
        ten  : out std_ulogic;
        doe  : out std_ulogic_vector(SM_W - 1 downto 0);
        dmo  : out std_ulogic_vector(SM_W - 1 downto 0);
        dmi  : in std_ulogic_vector(SM_W - 1 downto 0);

        -- Application Interface
        pre : in std_ulogic;
        sta : in std_ulogic;
        cpc : in unsigned(INSTD-1 downto 0);
        ins : out inst_rec_t
        
    );
end entity SerialInstructionIf;

architecture rtl of SerialInstructionIf is
    signal cmd  :  std_ulogic_vector(1 downto 0);
    signal addr :  unsigned(SM_AW-1 downto 0);
    signal dso  :  std_ulogic_vector(SM_W*3-1 downto 0);
begin
    cmd <= sta & pre;
    addr <= cpc;

    smif : entity work.SerialMemoryMasterIf
        port map(
            clk  => clk,
            rst  => rst,
            ten  => ten,
            doe  => doe,
            dmo  => dmo,
            dmi  => dmi,
            cmd  => cmd,
            addr => addr,
            dso  => dso
    );

    ins <= v2inst(dso);
    
end architecture rtl;