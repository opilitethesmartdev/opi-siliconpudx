----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	Register bank
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.core_pkg.all;
use work.register_pkg.all;

entity RegisterBank is
    port (
        clk : in std_ulogic;
        rst : in std_ulogic;
        
        cmd  : in  std_ulogic_vector(1 downto 0); --[read][write]; xor = en
        
        -- Mirror mode
        addr : in  unsigned(WORDWIDTH - 1 downto 0); 
        din  : in  std_ulogic_vector(WORDWIDTH - 1 downto 0);
        dout : out std_ulogic_vector(WORDWIDTH - 1 downto 0);
        
        -- Singular mode
        rd_a : in std_ulogic;
        rd_b : in std_ulogic;

        addr_a : in unsigned(REGD - 1 downto 0);
        addr_b : in unsigned(REGD - 1 downto 0);
        
        dout_a : out std_ulogic_vector(WORDWIDTH - 1 downto 0);
        dout_b : out std_ulogic_vector(WORDWIDTH - 1 downto 0);   
        
        -- MMIO
        mm_i : in  reg_array_t(0 to 2**MMIOD-1);
        mm_o : out reg_array_t(0 to 2**MMIOD-1);
        mm_n : in  std_ulogic_vector(2**MMIOD-1 downto 0);   -- new data in
        mm_u : out std_ulogic_vector(2**MMIOD-1 downto 0);   -- new data out

        -- MMIO configuration
        mm_d : in std_ulogic_vector(2**MMIOD-1 downto 0) -- direction, 1 = output
    );
end entity RegisterBank;

architecture rtl of RegisterBank is
    signal wren0 :  std_ulogic;
    signal addr0 :  unsigned(REGD-1 downto 0);
    signal di0   :  std_ulogic_vector(WORDWIDTH-1 downto 0);
    signal do0   :  std_ulogic_vector(WORDWIDTH-1 downto 0);
    signal addr1 :  unsigned(REGD-1 downto 0);
    signal do1   :  std_ulogic_vector(WORDWIDTH-1 downto 0);

    signal rda_dl : std_ulogic;
    signal rdb_dl : std_ulogic;
    signal cmdl   : std_ulogic_vector(1 downto 0);

    signal mmio_mode, mmio_mode_dl : std_ulogic;
    signal mmio_dout : std_ulogic_vector(WORDWIDTH-1 downto 0);
    signal mmio      : reg_array_t(0 to 2**MMIOD-1);
    signal mm_ud     : std_ulogic_vector(2**MMIOD-1 downto 0);
begin   
    -- Signal primitives
        rda_shift : entity work.n_shift1b
            generic map( DELAY => 1 )
            port map(
                clk => clk,
                rst => rst,
                i   => rd_a,
                o   => rda_dl
            );

        rdb_shift : entity work.n_shift1b
            generic map( DELAY => 1 )
            port map(
                clk => clk,
                rst => rst,
                i   => rd_b,
                o   => rdb_dl
            );

        mm_shift : entity work.n_shift1b
            generic map( DELAY => 1 )
            port map(
                clk => clk,
                rst => rst,
                i   => mmio_mode,
                o   => mmio_mode_dl
            );

        mm_u_shift : entity work.n_shift
            generic map( 
                DELAY => 1,
                WIDTH => 2**MMIOD 
            )
            port map(
                clk => clk,
                rst => rst,
                i   => mm_ud,
                o   => mm_u
            );

        cmd_shift : entity work.n_shift
            generic map(
                DELAY => 1,
                WIDTH => 2
            )
            port map(
                clk => clk,
                rst => rst,
                i   => cmd,
                o   => cmdl
            );


    -- SRAM
        sram : entity work.dpsram
            port map(
                clk   => clk,
                wren0 => wren0,
                addr0 => addr0,
                di0   => di0,
                do0   => do0,
                wren1 => '0',
                addr1 => addr1,
                di1   => (others => '0'),
                do1   => do1
            );

    -- Logic
        -- SRAM Assignments
            addr1 <= addr_b when rd_b = '1' else (others => '0');
            dout_b <= do1 when rdb_dl = '1' else (others => '0');

            addr0 <= addr_a                     when rd_a = '1' 
                else addr(REGD-1 downto 0) when (xor cmd) = '1' and mmio_mode = '0'
                else (others => '0');
        
            dout_a <= do0 when rda_dl = '1'                 else (others => '0');
            dout   <= do0 when rda_dl = '0' and cmdl = "10" and  mmio_mode_dl = '0' 
                 else mmio_dout when mmio_mode_dl = '1'
                 else (others => '0');

            wren0 <= '1' when rd_a = '0' and cmd = "01" else '0'; 
            di0 <= din when cmd = "01" else (others => '0');

        -- MMIO Process

            mmio_seq : process(rst, clk)
            begin
                if rst = '1' then
                    mmio <= (others => (others => '0'));
                    mm_o <= (others => (others => '0'));
                    mmio_dout <= (others => '0');
                elsif rising_edge(clk) then
                    for i in 0 to 2**MMIOD-1 loop
                        if mm_d(i) = '1' then
                            mm_o(i) <= mmio(i);

                            if mmio_mode = '1' and cmd = "01" then
                                mmio(to_integer(addr(MMIOD-1 downto 0))) <= din;
                                mm_ud(i) <= '1';
                            end if;
                        else
                            mmio(i) <= mm_i(i) when mm_n(i) = '1';
                        end if;

                        if mmio_mode = '1' and cmd = "10" then
                            mmio_dout <= mmio(to_integer(addr(MMIOD-1 downto 0)));
                        end if;
                    end loop;
                end if;
            end process mmio_seq;

        -- MMIO Assignments
            mmio_mode <= '1' when addr(WORDWIDTH-1) = '1' and (xor cmd) = '1' else '0';
end architecture;