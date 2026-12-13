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
        rotate : in std_ulogic;
        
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

        -- Secondary access
        mmmu : in std_ulogic;
        mmsc : in  std_ulogic_vector(2 downto 0);
        mmsa : in  unsigned(WORDWIDTH - 1 downto 0); 
        mmsi : in  std_ulogic_vector(WORDWIDTH - 1 downto 0);
        mmso : out std_ulogic_vector(WORDWIDTH - 1 downto 0);
        mmsu : out std_ulogic;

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
            ms1o1 : in  std_ulogic_vector(7 downto 0);

        -- SRAM Access (secondary)
            ss0w0 : out std_ulogic;
            ss0a0 : out unsigned(6 downto 0);
            ss0i0 : out std_ulogic_vector(7 downto 0);
            ss0o0 : in  std_ulogic_vector(7 downto 0);

            ss0w1 : out std_ulogic;
            ss0a1 : out unsigned(6 downto 0);
            ss0i1 : out std_ulogic_vector(7 downto 0);
            ss0o1 : in  std_ulogic_vector(7 downto 0);

            ss1w0 : out std_ulogic;
            ss1a0 : out unsigned(6 downto 0);
            ss1i0 : out std_ulogic_vector(7 downto 0);
            ss1o0 : in  std_ulogic_vector(7 downto 0);

            ss1w1 : out std_ulogic;
            ss1a1 : out unsigned(6 downto 0);
            ss1i1 : out std_ulogic_vector(7 downto 0);
            ss1o1 : in  std_ulogic_vector(7 downto 0)
    );
end entity RegisterBank;

architecture rtl of RegisterBank is
    -- Internal FSM Signals
        type ss_t is (res, idl, pc, ww, fd, wr, rd, ld);
        signal ss, ssn : ss_t;
        signal phasef, phasestillf : std_ulogic;
    
    -- Internal SRAM Merge signals
        signal m0w :  std_ulogic;
        signal m0a :  unsigned(WORDWIDTH-1 downto 0);
        signal m0i :  std_ulogic_vector(WORDWIDTH-1 downto 0);
        signal m0o :  std_ulogic_vector(WORDWIDTH-1 downto 0);

        signal m1w :  std_ulogic;
        signal m1a :  unsigned(WORDWIDTH-1 downto 0);
        signal m1i :  std_ulogic_vector(WORDWIDTH-1 downto 0);
        signal m1o :  std_ulogic_vector(WORDWIDTH-1 downto 0);

        signal s0w :  std_ulogic;
        signal s0a :  unsigned(WORDWIDTH-1 downto 0);
        signal s0i :  std_ulogic_vector(WORDWIDTH-1 downto 0);
        signal s0o :  std_ulogic_vector(WORDWIDTH-1 downto 0);

        signal s1w :  std_ulogic;
        signal s1a :  unsigned(WORDWIDTH-1 downto 0);
        signal s1i :  std_ulogic_vector(WORDWIDTH-1 downto 0);
        signal s1o :  std_ulogic_vector(WORDWIDTH-1 downto 0);
    
    -- Internal SRAM Mux signals
        signal maw :  std_ulogic;
        signal maa :  unsigned(WORDWIDTH-1 downto 0);
        signal mai :  std_ulogic_vector(WORDWIDTH-1 downto 0);
        signal mao :  std_ulogic_vector(WORDWIDTH-1 downto 0);

        signal mbw :  std_ulogic;
        signal mba :  unsigned(WORDWIDTH-1 downto 0);
        signal mbi :  std_ulogic_vector(WORDWIDTH-1 downto 0);
        signal mbo :  std_ulogic_vector(WORDWIDTH-1 downto 0);

        signal saw :  std_ulogic;
        signal saa :  unsigned(WORDWIDTH-1 downto 0);
        signal sai :  std_ulogic_vector(WORDWIDTH-1 downto 0);
        signal sao :  std_ulogic_vector(WORDWIDTH-1 downto 0);

        signal sbw :  std_ulogic;
        signal sba :  unsigned(WORDWIDTH-1 downto 0);
        signal sbi :  std_ulogic_vector(WORDWIDTH-1 downto 0);
        signal sbo :  std_ulogic_vector(WORDWIDTH-1 downto 0);
    
    -- Secondary Interface FFs    
        signal sc, scff : std_ulogic_vector(2 downto 0);
        signal sa, saff : unsigned(WORDWIDTH - 1 downto 0); 
        signal si, siff : std_ulogic_vector(WORDWIDTH - 1 downto 0);
        signal so, soff : std_ulogic_vector(WORDWIDTH - 1 downto 0);
        
        signal isc : std_ulogic_vector(2 downto 0);
        signal isa : unsigned(WORDWIDTH - 1 downto 0); 
        signal isi : std_ulogic_vector(WORDWIDTH - 1 downto 0);
        signal iso : std_ulogic_vector(WORDWIDTH - 1 downto 0);

    -- Internal state controls
        signal rotint : std_ulogic;
        signal amms, bmms : std_ulogic;
        signal ammsel, bmmsel : std_ulogic;
        signal amma, bmma : std_ulogic;
        signal ammi, bmmi : std_ulogic;
        signal mmasliceff : std_ulogic;
begin 
    -- Signal primitives
        fdelay : entity work.n_delay
            generic map(
                DELAY => 3
            )
            port map(
                clk => clk,
                rst => rst,
                i   => phasef,
                o   => phasestillf
        ); phasef <= '1' when phase.adv = '1' and phase.advp = f else '0';

        arif_mm_dff_a : process(rst, clk) begin
            if rst = '1' then amms <= '0'; ammi <= '0'; ammsel <= '0';
            elsif falling_edge(clk) then
                ammi <= amma;
                amms <= ammi;
                ammsel <= amma or ammi;
            end if;
        end process arif_mm_dff_a;

        arif_mm_dff_b : process(rst, clk) begin
            if rst = '1' then bmmi <= '0'; bmms <= '0'; bmmsel <= '0';
            elsif falling_edge(clk) then
                bmmi <= bmma;
                bmms <= bmmi;
                bmmsel <= bmma or bmmi;
            end if;
        end process arif_mm_dff_b;

        mmaslice_seq : process(rst, clk) begin
            if rst = '1' then           mmasliceff <= '0';
            elsif rising_edge(clk) then mmasliceff <= and addr(WORDWIDTH-1 downto MMIOD);
            end if;
        end process mmaslice_seq;

    
    -- Secondary Interface
        ff: process(rst, clk)
        begin
            if rst = '1' then
                ss <= res;

                scff <= (others => '0');
                saff <= (others => '0');
                siff <= (others => '0');   
                soff <= (others => '0'); 
                
            elsif rising_edge(clk) then
                ss <= ssn;

                scff <= sc;
                saff <= sa;
                siff <= si;
                soff <= so;
            end if;
        end process ff;
        
        fsm: process(all)
        begin
            case ss is
                when res => ssn <= idl;
                when idl => ssn <= pc when mmmu = '1' and (xor mmsc(1 downto 0)) = '1' else idl;
                when pc  => ssn <= ww;-- when pcv = '1' else res;
                when ww  => ssn <= fd when phase.o = d or phasestillf = '1' else ww;
                when fd  => ssn <= rd when scff(1 downto 0) = "10"
                              else wr when scff(1 downto 0) = "01"
                              else res;
                when rd  => ssn <= ld;
                when wr  => ssn <= ld;
                when ld  => ssn <= res;
                when others => ssn <= ss;
            end case;
        end process fsm;
        
        main: process(all)
        begin
            sc <= scff;
            sa <= saff;
            si <= siff;
            so <= soff;

            isc <= (others => '0');
            isa <= (others => '0');
            isi <= (others => '0');

            mmsu <= '0';
            mmso <= (others => '0');

            case ss is
                when res =>
                    sc <= (others => '0');
                    sa <= (others => '0');
                    si <= (others => '0');
                    so <= (others => '0');

                when idl =>
                    sc <= mmsc;
                    sa <= mmsa;
                    si <= mmsi;
                when pc  =>
                when ww  =>
                when fd  =>
                    isc <= sc;
                    isa <= sa;
                    isi <= si;
                when wr  =>
                    isc <= sc;
                    isa <= sa;
                    isi <= si;
                when rd  =>
                    so <= iso;
                when ld  =>
                    mmsu <= '1';
                    mmso <= soff when scff(1 downto 0) = "10";
                when others =>
            end case;
        end process main;
    -- SRAM Mergers
        mergem0 : entity work.SramMergeIf
            port map(
                clk => clk,
                rst => rst,
                t_w => m0w,
                t_a => m0a,
                t_i => m0i,
                t_o => m0o,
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
                t_w => m1w,
                t_a => m1a,
                t_i => m1i,
                t_o => m1o,
                s0w => ms0w1,
                s0a => ms0a1,
                s0i => ms0i1,
                s0o => ms0o1,
                s1w => ms1w1,
                s1a => ms1a1,
                s1i => ms1i1,
                s1o => ms1o1
        );
        merges0 : entity work.SramMergeIf
            port map(
                clk => clk,
                rst => rst,
                t_w => s0w,
                t_a => s0a,
                t_i => s0i,
                t_o => s0o,
                s0w => ss0w0,
                s0a => ss0a0,
                s0i => ss0i0,
                s0o => ss0o0,
                s1w => ss1w0,
                s1a => ss1a0,
                s1i => ss1i0,
                s1o => ss1o0
        );
        merges1 : entity work.SramMergeIf
            port map(
                clk => clk,
                rst => rst,
                t_w => s1w,
                t_a => s1a,
                t_i => s1i,
                t_o => s1o,
                s0w => ss0w1,
                s0a => ss0a1,
                s0i => ss0i1,
                s0o => ss0o1,
                s1w => ss1w1,
                s1a => ss1a1,
                s1i => ss1i1,
                s1o => ss1o1
        );
    -- SRAM Crossover Mux
        muxifa : entity work.SramCrossoverIf
            port map(
                sel => rotint,
                taw => maw,
                taa => maa,
                tai => mai,
                tao => mao,

                tbw => saw,
                tba => saa,
                tbi => sai,
                tbo => sao,

                saw => m0w,
                saa => m0a,
                sai => m0i,
                sao => m0o,

                sbw => s0w,
                sba => s0a,
                sbi => s0i,
                sbo => s0o
        );
        muxifb : entity work.SramCrossoverIf
            port map(
                sel => rotint,
                taw => mbw,
                taa => mba,
                tai => mbi,
                tao => mbo,

                tbw => sbw,
                tba => sba,
                tbi => sbi,
                tbo => sbo,

                saw => m1w,
                saa => m1a,
                sai => m1i,
                sao => m1o,

                sbw => s1w,
                sba => s1a,
                sbi => s1i,
                sbo => s1o
        );

        muxguard : entity work.PhasedUpdateGuardIf
            port map(
                clk         => clk,
                rst         => rst,
                phase_allow => phasestillf,
                trq         => rotate,
                o           => rotint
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

                saw <= '0';
                saa <= (others => '0');
                sai <= (others => '0');

                dout_a <= (others => '0');
                dout_b <= (others => '0');
                dout <= (others => '0');
                iso <= (others => '0');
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
                    if ammsel = '1' then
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
                    if bmmsel = '1' then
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
                    if isc(2) = '1' then
                        maw <= '1' when isc(1 downto 0) = "01" else '0';
                        maa <= isa;
                        mai <= isi;
                        iso <= mao;
                    else
                        saw <= '1' when isc(1 downto 0) = "01" else '0';
                        saa <= isa;
                        sai <= isi;
                        iso <= sao;
                    end if;
                when others => -- d
                    mmaslice := and exa(WORDWIDTH-1 downto MMIOD);
                    if exc(2) = '1' then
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
                    else
                        saw <= '1' when exc(1 downto 0) = "01" else '0';
                        saa <= exa;
                        sai <= exi;
                        exo <= sao;
                    end if;
            end case;
        end process arb;
end architecture;