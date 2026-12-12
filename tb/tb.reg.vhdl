----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	Register Bank testbench
----------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.stop;

use work.uart_pkg.all;
use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity tb_reg is
end entity tb_reg;

architecture sim of tb_reg is
    signal clk  :  std_ulogic := '0';
    signal rst  :  std_ulogic;

    signal phase  :  phase_rec_t;
    signal rw     :  std_ulogic_vector(1 downto 0);
    signal addr   :  unsigned(WORDWIDTH-1 downto 0);
    signal din    :  std_ulogic_vector(WORDWIDTH-1 downto 0);
    signal dout   :  std_ulogic_vector(WORDWIDTH-1 downto 0);
    signal addr_a :  unsigned(WORDWIDTH-1 downto 0);
    signal dout_a :  std_ulogic_vector(WORDWIDTH-1 downto 0);
    signal addr_b :  unsigned(WORDWIDTH-1 downto 0);
    signal dout_b :  std_ulogic_vector(WORDWIDTH-1 downto 0);
    signal mmsc   :  std_ulogic_vector(2 downto 0);
    signal mmsa   :  unsigned(WORDWIDTH-1 downto 0);
    signal mmsi   :  std_ulogic_vector(WORDWIDTH-1 downto 0);
    signal mmso   :  std_ulogic_vector(WORDWIDTH-1 downto 0);
    signal mmsu   :  std_ulogic;
    signal mmmc   :  std_ulogic_vector(1 downto 0);
    signal mmma   :  unsigned(MMIOD-1 downto 0);
    signal mmmi   :  std_ulogic_vector(WORDWIDTH-1 downto 0);
    signal mmmo   :  std_ulogic_vector(WORDWIDTH-1 downto 0);


begin
    clk <= (not clk) after 20 ns;
    rst <= '1', '0' after 80 ns;

        regbank : entity work.RegisterBank
            port map(
                clk    => clk,
                rst    => rst,
                phase  => phase,
                rw     => rw,
                addr   => addr,
                din    => din,
                dout   => dout,
                addr_a => addr_a,
                dout_a => dout_a,
                addr_b => addr_b,
                dout_b => dout_b,
                mmsc   => mmsc,
                mmsa   => mmsa,
                mmsi   => mmsi,
                mmso   => mmso,
                mmsu   => mmsu,
                mmmc   => mmmc,
                mmma   => mmma,
                mmmi   => mmmi,
                mmmo   => mmmo
        );

    testbench : process
    begin


        report "Finish";
        wait for 400 ns;
        stop;
    end process testbench;
    
end architecture sim;