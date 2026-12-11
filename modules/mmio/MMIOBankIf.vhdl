----------------------------------------------------------------------------
-- Project		:	OPI-SiliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	Memory Mapped IO Bank Interface
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity MMIOBankIf is
    generic(
        DIRCFG : std_ulogic_vector(0 to 2**MMIOD-1)
                  := x"02_FF_DD_ED"
                  -- 0000 0010
                  -- 1111 1111
                  -- 1101 1101
                  -- 1110 1101
    );
    port (
        clk : in std_ulogic;
        rst : in std_ulogic;

        -- Master Interface
        rw   : in  std_ulogic_vector(1 downto 0);
        addr : in  unsigned(MMIOD-1 downto 0);
        mmmi : in  std_ulogic_vector(WORDWIDTH-1 downto 0);
        mmmo : out std_ulogic_vector(WORDWIDTH-1 downto 0);

        -- Register interface
        mm_i : in reg_array_t(0 to 2**MMIOD-1);
        mmui : in std_ulogic_vector(2**MMIOD-1 downto 0);

        mm_o : out reg_array_t(0 to 2**MMIOD-1);
        mmuo : out std_ulogic_vector(2**MMIOD-1 downto 0);

        -- Parallel Read Interface
        mmapa : in  unsigned(MMIOD-1 downto 0);
        mmapo : out std_ulogic_vector(WORDWIDTH-1 downto 0);

        mmbpa : in  unsigned(MMIOD-1 downto 0);
        mmbpo : out std_ulogic_vector(WORDWIDTH-1 downto 0)
    );
end entity MMIOBankIf;

architecture rtl of MMIOBankIf is
    signal mm   : reg_array_t(0 to 2**MMIOD-1);
begin
    seq_mr : process (clk, rst)
    begin
        if rst = '1' then
            mmmo <= (others => '0');
        elsif rising_edge(clk) then
            mmmo <= (others => '0');

            if rw = "10" then
                mmmo <= mm(to_integer(addr));
            end if;

            mmapo <= mm(to_integer(mmapa));
            mmbpo <= mm(to_integer(mmbpa));
        end if;
    end process seq_mr;
    
    seq_mm : for i in 0 to 2**MMIOD-1 generate
        s : if DIRCFG(i) = '1' generate
            so : process(rst, clk)
            begin
                if rst = '1' then
                    mm_o(i) <= (others => '0');
                    mm(i) <= (others => '0');
                    mmuo(i) <= '0';
                elsif rising_edge(clk) then
                    if rw = "01" and to_integer(addr) = i then
                        mm(i)  <= mmmi;
                        mm_o(i) <= mmmi;
                        mmuo(i) <= '1';
                    else
                        mmuo(i) <= '0';
                    end if;
                end if;
            end process so;
        else generate
            si : process(rst, clk)
            begin
                if rst = '1' then
                    mm(i) <= (others => '0');
                    mm_o(i) <= (others => '0');
                    mmuo(i) <= '0';
                elsif rising_edge(clk) then
                    mm_o(i) <= (others => '0');

                    if mmui(i) = '1' then
                        mm(i) <= mm_i(i);
                    end if;

                    if rw = "01" and to_integer(addr) = i then
                        mmuo(i) <= '1';
                    else
                        mmuo(i) <= '0';
                    end if;
                end if;
            end process si;
        end generate s;
    end generate seq_mm;
end architecture rtl;