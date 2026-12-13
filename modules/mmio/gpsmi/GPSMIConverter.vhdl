----------------------------------------------------------------------------
-- Project		:	OPI-SiliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	General Purpose Serial MMIO Interface
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity GPSMIConverter is
    generic(
        DIR : natural := 1 -- 1=output;0=input
    );
    port (
        clk : in std_ulogic;
        rst : in std_ulogic;

        gpsmi_o_en : in  std_ulogic;
        gpsmi_mm_i : in  std_ulogic_vector(WORDWIDTH-1 downto 0);
        gpsmi_o    : out std_ulogic;

        gpsmi_mm_o : out std_ulogic_vector(WORDWIDTH-1 downto 0);
        gpsmi_u : out std_ulogic;
        gpsmi_i : in  std_ulogic
    );
end entity GPSMIConverter;

architecture rtl of GPSMIConverter is
    signal gpsmiio : std_ulogic_vector(WORDWIDTH-1 downto 0);
    signal shift : std_ulogic_vector(WORDWIDTH-1 downto 0);
    signal cnt : unsigned(3 downto 0);

    signal tb, fn, gpsmiii : std_ulogic;
begin
    proc_out : if DIR = 1 generate
        enff : process(rst, clk) begin
            if rst = '1' then tb <= '0';
            elsif rising_edge(clk) then
                if gpsmi_o_en = '1' then tb <= '1';
                elsif fn = '1' then      tb <= '0';
                end if;
            end if;
        end process enff;

        dshift : entity work.n_shift
            generic map(
                DELAY => 1,
                WIDTH => WORDWIDTH
            )
            port map(
                clk => clk,
                rst => rst,
                i   => gpsmi_mm_i,
                o   => gpsmiio
        );


        p : process(rst, clk)
        begin
            if rst = '1' then
                shift <= (others => '0');
                cnt <= (others => '0');
                gpsmi_o <= '0';
                fn <= '0';
            elsif rising_edge(clk) then
                if tb = '1' then
                    if cnt = 0 then
                        shift <= gpsmiio;
                        cnt <= cnt + 1;
                        gpsmi_o <= '1';
                    elsif cnt < 9 then
                        shift <= '0' & shift(WORDWIDTH-1 downto 1);
                        cnt <= cnt + 1;
                        gpsmi_o <= shift(0);

                        fn <= '1' when cnt = 8 else '0';
                    else
                        gpsmi_o <= '0';
                    end if;
                else
                    shift <= (others => '0');
                    cnt <= (others => '0');
                    gpsmi_o <= '0';
                    fn <= '0';
                end if;
            end if;
        end process p;
    end generate proc_out;      

    proc_in : if DIR = 0 generate
        enff : process(rst, clk) begin
            if rst = '1' then tb <= '0';
            elsif rising_edge(clk) then
                if gpsmi_i = '1' then tb <= '1';
                elsif fn = '1' then      tb <= '0';
                end if;
            end if;
        end process enff;

        inshift : entity work.n_shift1b
            generic map(
                DELAY => 1
            )
            port map(
                clk => clk,
                rst => rst,
                i   => gpsmi_i,
                o   => gpsmiii
        );


        p : process(rst, clk)
        begin
            if rst = '1' then
                fn <= '0';
                cnt <= (others => '0');
                shift <= (others => '0');
                gpsmi_mm_o <= (others => '0');
                gpsmi_u <= '0';
            elsif rising_edge(clk) then
                if tb = '1' then
                    cnt <= cnt + 1;
                    shift <= gpsmiii & shift(WORDWIDTH-1 downto 1);

                    fn <= '1' when cnt = 8 else '0';  
                    if cnt = 9 then
                        gpsmi_mm_o <= shift;
                        gpsmi_u <= '1';
                    end if;
                else
                    fn <= '0';
                    cnt <= (others => '0');
                    shift <= (others => '0');
                    gpsmi_mm_o <= (others => '0');
                    gpsmi_u <= '0';
                end if;
            end if;
        end process p;
    end generate proc_in;
end architecture rtl;