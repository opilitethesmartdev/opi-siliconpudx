----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	FPGA register test harness
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.sm_pkg.all;
use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity fpga_regtest is
    port (
        clk : in std_ulogic;
        rst : in std_ulogic
        
    );
end entity fpga_regtest;

architecture rtl of fpga_regtest is
    signal re_cmd    :  std_ulogic_vector(1 downto 0);
    signal re_addr   :  unsigned(WORDWIDTH-1 downto 0);
    signal re_i   :  std_ulogic_vector(WORDWIDTH-1 downto 0);
    signal re_o   :  std_ulogic_vector(WORDWIDTH-1 downto 0);
begin
    i_RegisterBank : entity work.RegisterBank
        port map(
            clk    => clk,
            rst    => rst,
            cmd    => re_cmd,
            addr   => re_addr,
            din    => re_i,
            dout   => re_o,
            rd_a   => '0',
            rd_b   => '0',
            addr_a => (others => '0'),
            addr_b => (others => '0'),
            dout_a => open,
            dout_b => open,
            mm_i   => (others => (others => '0')),
            mm_o   => open,
            mm_d   => (others => '0')
    );
    
    
    
end architecture rtl;