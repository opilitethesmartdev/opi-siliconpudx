----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	FPGA ASIC harness
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.sm_pkg.all;
use work.uart_pkg.all;
use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity fpga_harness is
    port (
        clk : in std_ulogic;
        rst : in std_ulogic;
        en  : in std_ulogic;
        o   : out std_ulogic;

        -- Memory Interface
        ten  : out std_ulogic;
        doe  : out std_ulogic_vector(SM_W - 1 downto 0);
        dmo  : out std_ulogic_vector(SM_W - 1 downto 0);
        dmi  : in std_ulogic_vector(SM_W - 1 downto 0);

        -- UART
        rx : in  std_ulogic;
        tx : out std_ulogic;

        -- GPIO
        pin_o : out std_ulogic_vector(3 downto 0);
        pin_i : in  std_ulogic_vector(3 downto 0);

        -- IOs
        gpsmi_o : out std_ulogic_vector(GPSMI_W-2 downto 0);
        gpsmi_i : in  std_ulogic_vector(GPSMI_W-1 downto 0)

    );
end entity fpga_harness;

architecture rtl of fpga_harness is
    signal oi : std_ulogic_vector(1 downto 0);
    -- GPSMI / GPIO Signal
        signal gpsmioi :  std_ulogic_vector(GPSMI_W-1 downto 0);
    
        signal pinio : std_ulogic_vector(WORDWIDTH-1 downto 0);

        signal pinup : std_ulogic;
    -- SRAM Ports
        signal ms0w0   :  std_ulogic;
        signal ms0a0   :  unsigned(6 downto 0);
        signal ms0i0   :  std_ulogic_vector(7 downto 0);
        signal ms0o0   :  std_ulogic_vector(7 downto 0);
        signal ms0w1   :  std_ulogic;
        signal ms0a1   :  unsigned(6 downto 0);
        signal ms0i1   :  std_ulogic_vector(7 downto 0);
        signal ms0o1   :  std_ulogic_vector(7 downto 0);
        signal ms1w0   :  std_ulogic;
        signal ms1a0   :  unsigned(6 downto 0);
        signal ms1i0   :  std_ulogic_vector(7 downto 0);
        signal ms1o0   :  std_ulogic_vector(7 downto 0);
        signal ms1w1   :  std_ulogic;
        signal ms1a1   :  unsigned(6 downto 0);
        signal ms1i1   :  std_ulogic_vector(7 downto 0);
        signal ms1o1   :  std_ulogic_vector(7 downto 0);
        signal ss0w0   :  std_ulogic;
        signal ss0a0   :  unsigned(6 downto 0);
        signal ss0i0   :  std_ulogic_vector(7 downto 0);
        signal ss0o0   :  std_ulogic_vector(7 downto 0);
        signal ss0w1   :  std_ulogic;
        signal ss0a1   :  unsigned(6 downto 0);
        signal ss0i1   :  std_ulogic_vector(7 downto 0);
        signal ss0o1   :  std_ulogic_vector(7 downto 0);
        signal ss1w0   :  std_ulogic;
        signal ss1a0   :  unsigned(6 downto 0);
        signal ss1i0   :  std_ulogic_vector(7 downto 0);
        signal ss1o0   :  std_ulogic_vector(7 downto 0);
        signal ss1w1   :  std_ulogic;
        signal ss1a1   :  unsigned(6 downto 0);
        signal ss1i1   :  std_ulogic_vector(7 downto 0);
        signal ss1o1   :  std_ulogic_vector(7 downto 0);
    
begin
    -- ASIC Entities
        asic : entity work.asic_harness
            port map(
                clk     => clk,
                rst     => rst,
                en      => en,
                o       => oi,
                ten     => ten,
                doe     => doe,
                dmo     => dmo,
                dmi     => dmi,
                gpsmi_o => gpsmioi,
                gpsmi_i => gpsmi_i,
                rx      => rx,
                tx      => tx,
                t3_ma   => open,
                t3_mb   => open,
                t3_mq   => (others => '0'),
                t3_mp   => open,
                t3_mu   => '0',
                    ms0w0   => ms0w0,
                    ms0a0   => ms0a0,
                    ms0i0   => ms0i0,
                    ms0o0   => ms0o0,
                    ms0w1   => ms0w1,
                    ms0a1   => ms0a1,
                    ms0i1   => ms0i1,
                    ms0o1   => ms0o1,
                    ms1w0   => ms1w0,
                    ms1a0   => ms1a0,
                    ms1i0   => ms1i0,
                    ms1o0   => ms1o0,
                    ms1w1   => ms1w1,
                    ms1a1   => ms1a1,
                    ms1i1   => ms1i1,
                    ms1o1   => ms1o1,
                    ss0w0   => ss0w0,
                    ss0a0   => ss0a0,
                    ss0i0   => ss0i0,
                    ss0o0   => ss0o0,
                    ss0w1   => ss0w1,
                    ss0a1   => ss0a1,
                    ss0i1   => ss0i1,
                    ss0o1   => ss0o1,
                    ss1w0   => ss1w0,
                    ss1a0   => ss1a0,
                    ss1i0   => ss1i0,
                    ss1o0   => ss1o0,
                    ss1w1   => ss1w1,
                    ss1a1   => ss1a1,
                    ss1i1   => ss1i1,
                    ss1o1   => ss1o1
            );
    
        sram : entity work.SramBank
            port map(
                clk  => clk,
                saw0 => ms0w0,
                saa0 => ms0a0,
                sai0 => ms0i0,
                sao0 => ms0o0,
                saw1 => ms0w1,
                saa1 => ms0a1,
                sai1 => ms0i1,
                sao1 => ms0o1,
                sbw0 => ms1w0,
                sba0 => ms1a0,
                sbi0 => ms1i0,
                sbo0 => ms1o0,
                sbw1 => ms1w1,
                sba1 => ms1a1,
                sbi1 => ms1i1,
                sbo1 => ms1o1,
                scw0 => ss0w0,
                sca0 => ss0a0,
                sci0 => ss0i0,
                sco0 => ss0o0,
                scw1 => ss0w1,
                sca1 => ss0a1,
                sci1 => ss0i1,
                sco1 => ss0o1,
                sdw0 => ss1w0,
                sda0 => ss1a0,
                sdi0 => ss1i0,
                sdo0 => ss1o0,
                sdw1 => ss1w1,
                sda1 => ss1a1,
                sdi1 => ss1i1,
                sdo1 => ss1o1
            ); 
    -- GPSMI converter
        gpsmio : entity work.GPSMIConverter
            generic map( DIR => 0 )
            port map(
                clk        => clk,
                rst        => rst,
                gpsmi_o_en => '0',
                gpsmi_mm_i => (others => '0'),
                gpsmi_o    => open,
                gpsmi_mm_o => pinio,
                gpsmi_u    => pinup,
                gpsmi_i    => gpsmioi(GPSMI_W-1)
            );

        gpioff : entity work.den_ffn
            generic map(
                W => 4
            )
            port map(
                clk => clk,
                rst => rst,
                en  => pinup,
                i   => pinio(3 downto 0),
                o   => pin_o
            );
        gpsmi_o <= gpsmioi(GPSMI_W - 2 downto 0);

    -- Combinatorial logic
        o <= or oi;
end architecture rtl;