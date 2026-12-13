----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	ASIC Toplevel FPGA Harness
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.sm_pkg.all;
use work.uart_pkg.all;
use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity tt_um_fpga is
    port (
        clk : in std_ulogic;
        rst_n : in  std_ulogic;
        ena   : in  std_ulogic;
        ui_in   : in  std_ulogic_vector(7 downto 0);
        uo_out  : out std_ulogic_vector(7 downto 0);
        uio_io  : inout std_ulogic_vector(7 downto 0)
    );
end entity tt_um_fpga;

architecture rtl of tt_um_fpga is
    component IOBUF
        port (
            O  : out   std_logic;
            IO : inout std_logic;
            I  : in    std_logic;
            OEN: in    std_logic
        );
    end component;

    signal uio_in  :  std_ulogic_vector(7 downto 0);
    signal uio_out :  std_ulogic_vector(7 downto 0);
    signal uio_oe  :  std_ulogic_vector(7 downto 0);
begin
    tt_um_opi_siliconpudx : entity work.tt_um_opi_siliconpudx
        port map(
            clk     => clk,
            rst_n   => rst_n,
            ena     => ena,
            ui_in   => ui_in,
            uo_out  => uo_out,
            uio_in  => uio_in,
            uio_out => uio_out,
            uio_oe  => uio_oe
    );

    uio_buf : for i in 0 to uio_oe'length-1 generate
        uio : IOBUF
            port map(
                O   => uio_in(i),
                IO  => uio_io(i),
                I   => uio_out(i),
                OEN => uio_oe(i)
        );    
    end generate;
end architecture rtl;