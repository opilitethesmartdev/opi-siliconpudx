----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	Instruction bank
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity InstructionBankIf is
    port (
        clk : in std_ulogic;
        rst : in std_ulogic;
        ena : in std_ulogic;
        
        cmd  : in  std_ulogic_vector(1 downto 0); --[read inst][read data]; xor = en;
        addr : in  unsigned(INSTD - 1 downto 0); 

        dout : out std_ulogic_vector(EMBDWIDTH - 1 downto 0);  
        inst : out inst_rec_t;  
        
        ram_en   : out std_ulogic;
        ram_wren : out std_ulogic;
        ram_mask : out std_ulogic_vector(IBWIDTH - 1 downto 0);
        ram_addr : out unsigned(INSTD - 1 downto 0);
        ram_dout : in std_ulogic_vector(IBWIDTH - 1 downto 0)
    );
end entity InstructionBankIf;

architecture rtl of InstructionBankIf is
    signal clk_n : std_ulogic;
    signal en, edr, eni : std_ulogic;
begin
    clk_n <= not clk;

    en <= (or cmd);
    edr <= '1' when cmd(0) = '1' else '0';
    eni <= en and not edr;

    ram_en <= en;
    ram_wren <= '1' when cmd = "01" else '0';

    ram_addr <= addr when en = '1' else (others => '0');  
    ram_mask <= (others => '1') when en = '1' else (others => '0');  
  
    dout <= ram_dout(IBWIDTH - 1 downto INSTW) when edr = '1' else (others => '0');  
    inst <= v2inst(ram_dout(INSTW - 1 downto 0)) when eni = '1' else INSTNULL; 
end architecture rtl;