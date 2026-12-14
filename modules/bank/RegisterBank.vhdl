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
        
        -- External control
        phase : in phase_rec_t;
        -- Mirror mode
        rw   : in  std_ulogic_vector(1 downto 0);
        addr : in  unsigned(WORDWIDTH - 1 downto 0); 
        din  : in  std_ulogic_vector(WORDWIDTH - 1 downto 0);
        dout : out std_ulogic_vector(WORDWIDTH - 1 downto 0);
        
        -- Parallel mode
        addr_a : in unsigned(WORDWIDTH - 1 downto 0);
        dout_a : out std_ulogic_vector(WORDWIDTH - 1 downto 0);

        addr_b : in unsigned(WORDWIDTH - 1 downto 0);        
        dout_b : out std_ulogic_vector(WORDWIDTH - 1 downto 0);


        -- External Access
        exc : in  std_ulogic_vector(2 downto 0);
        exa : in  unsigned(WORDWIDTH - 1 downto 0); 
        exi : in  std_ulogic_vector(WORDWIDTH - 1 downto 0);
        exo : out std_ulogic_vector(WORDWIDTH - 1 downto 0);

        -- MMIO Passthrough
        mmmc : out std_ulogic_vector(1 downto 0);
        mmma : out unsigned(MMIOD-1 downto 0);
        mmmi : out std_ulogic_vector(WORDWIDTH-1 downto 0);
        mmmo : in  std_ulogic_vector(WORDWIDTH-1 downto 0);
        
        -- MMIO Parallel Read Interface
        mmapa : out unsigned(MMIOD-1 downto 0);
        mmapo : in  std_ulogic_vector(WORDWIDTH-1 downto 0);

        mmbpa : out unsigned(MMIOD-1 downto 0);
        mmbpo : in  std_ulogic_vector(WORDWIDTH-1 downto 0);

        -- SRAM Access (master)
            ms0w0 : out std_ulogic;
            ms0a0 : out unsigned(6 downto 0);
            ms0i0 : out std_ulogic_vector(7 downto 0);
            ms0o0 : in  std_ulogic_vector(7 downto 0);

            ms0w1 : out std_ulogic;
            ms0a1 : out unsigned(6 downto 0);
            ms0i1 : out std_ulogic_vector(7 downto 0);
            ms0o1 : in  std_ulogic_vector(7 downto 0);

            ms1w0 : out std_ulogic;
            ms1a0 : out unsigned(6 downto 0);
            ms1i0 : out std_ulogic_vector(7 downto 0);
            ms1o0 : in  std_ulogic_vector(7 downto 0);

            ms1w1 : out std_ulogic;
            ms1a1 : out unsigned(6 downto 0);
            ms1i1 : out std_ulogic_vector(7 downto 0);
            ms1o1 : in  std_ulogic_vector(7 downto 0)
    );
end entity RegisterBank;

architecture rtl of RegisterBank is
    -- Main dual-port SRAM access signals.
        signal maw :  std_ulogic;
        signal maa :  unsigned(WORDWIDTH-1 downto 0);
        signal mai :  std_ulogic_vector(WORDWIDTH-1 downto 0);
        signal mao :  std_ulogic_vector(WORDWIDTH-1 downto 0);

        signal mbw :  std_ulogic;
        signal mba :  unsigned(WORDWIDTH-1 downto 0);
        signal mbi :  std_ulogic_vector(WORDWIDTH-1 downto 0);
        signal mbo :  std_ulogic_vector(WORDWIDTH-1 downto 0);

    -- Internal state controls
        signal amms, bmms : std_ulogic;
        signal amma, bmma : std_ulogic;
        signal ammi, bmmi : std_ulogic;
        signal mmasliceff : std_ulogic;
begin 
    -- Signal primitives
        arif_mm_dff_a : process(rst, clk) begin
            if rst = '1' then amms <= '0'; ammi <= '0';
            elsif falling_edge(clk) then ammi <= amma; amms <= ammi;
            end if;
        end process arif_mm_dff_a;

        arif_mm_dff_b : process(rst, clk) begin
            if rst = '1' then bmmi <= '0'; bmms <= '0';
            elsif falling_edge(clk) then bmmi <= bmma; bmms <= bmmi;
            end if;
        end process arif_mm_dff_b;

        mmaslice_seq : process(rst, clk) begin
            if rst = '1' then           mmasliceff <= '0';
            elsif rising_edge(clk) then mmasliceff <= and addr(WORDWIDTH-1 downto MMIOD);
            end if;
        end process mmaslice_seq;

    
    -- Both operand ports use one 256x8 memory space.
        -- Address bit 7 selects macro A/B; each macro remains dual-port.
        mergem0 : entity work.SramMergeIf
            port map(
                clk => clk,
                rst => rst,
                t_w => maw,
                t_a => maa,
                t_i => mai,
                t_o => mao,
                s0w => ms0w0,
                s0a => ms0a0,
                s0i => ms0i0,
                s0o => ms0o0,
                s1w => ms1w0,
                s1a => ms1a0,
                s1i => ms1i0,
                s1o => ms1o0
        );
        mergem1 : entity work.SramMergeIf
            port map(
                clk => clk,
                rst => rst,
                t_w => mbw,
                t_a => mba,
                t_i => mbi,
                t_o => mbo,
                s0w => ms0w1,
                s0a => ms0a1,
                s0i => ms0i1,
                s0o => ms0o1,
                s1w => ms1w1,
                s1a => ms1a1,
                s1i => ms1i1,
                s1o => ms1o1
        );

    -- SRAM Phase Arbiter
        arb : process(all)
            variable mmaslice : std_ulogic;
        begin
            -- Defaults
                mmaslice := '0';
                amma <= '0';
                bmma <= '0';
                
                mmapa <= (others => '0');
                mmbpa <= (others => '0');

                maw <= '0';
                maa <= (others => '0');
                mai <= (others => '0');

                mbw <= '0';
                mba <= (others => '0');
                mbi <= (others => '0');

                mmmc <= "00";
                mmma <= (others => '0');
                mmmi <= (others => '0');
                dout_a <= (others => '0');
                dout_b <= (others => '0');
                dout <= (others => '0');
                exo <= (others => '0');

            case phase.o is
                when a =>
                    amma <= and addr_a(WORDWIDTH-1 downto MMIOD);
                    bmma <= and addr_b(WORDWIDTH-1 downto MMIOD);

                    -- Keep the MMIO read address independent of the MMIO select.
                    -- The read data is ignored when the SRAM path is selected, so
                    -- gating this address only adds a half-cycle path through the
                    -- MMIO read mux (falling-edge ammi -> mmapa -> mmapo register).
                    mmapa <= addr_a(MMIOD-1 downto 0);
                    if (amms or ammi) = '1' then
                        dout_a <= mmapo;
                    else
                        maw <= '0';
                        maa <= addr_a;
                        mai <= (others => '0');
                        dout_a <= mao;
                    end if;

                    -- As above, the parallel MMIO read address may run
                    -- continuously; dout_b selects it only for MMIO accesses.
                    mmbpa <= addr_b(MMIOD-1 downto 0);
                    if (bmms or bmmi) = '1' then
                        dout_b <= mmbpo;
                    else
                        mbw <= '0';
                        mba <= addr_b;
                        mbi <= (others => '0');
                        dout_b <= mbo;
                    end if;
                when e =>
                    mmaslice := and addr(WORDWIDTH-1 downto MMIOD);

                    if (mmaslice or mmasliceff) = '1' then
                        mmmc <= rw;
                        mmma <= addr(MMIOD-1 downto 0);
                        mmmi <= din;
                        dout <= mmmo;
                    else
                        maw <= '1' when rw = "01" else '0';
                        maa <= addr;
                        mai <= din;
                        dout <= mao;
                    end if;
                when f =>
                    null;
                when others => -- d
                    -- All external memory accesses use the remaining primary space.
                    mmaslice := and exa(WORDWIDTH-1 downto MMIOD);
                    if mmaslice = '1' then
                        mmmc <= exc(1 downto 0);
                        mmma <= exa(MMIOD-1 downto 0);
                        mmmi <= exi;
                        exo <= mmmo;
                    else
                        maw <= '1' when exc(1 downto 0) = "01" else '0';
                        maa <= exa;
                        mai <= exi;
                        exo <= mao;
                    end if;
            end case;
        end process arb;
end architecture;