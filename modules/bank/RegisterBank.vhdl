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
        
        -- External phase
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

        -- Secondary access
        mmsc : in  std_ulogic_vector(2 downto 0);
        mmsa : in  unsigned(WORDWIDTH - 1 downto 0); 
        mmsi : in  std_ulogic_vector(WORDWIDTH - 1 downto 0);
        mmso : out std_ulogic_vector(WORDWIDTH - 1 downto 0);
        mmsu : out std_ulogic;

        -- MMIO Passthrough
        mmmc : out std_ulogic_vector(1 downto 0);
        mmma : out unsigned(MMIOD-1 downto 0);
        mmmi : out std_ulogic_vector(WORDWIDTH-1 downto 0);
        mmmo : in  std_ulogic_vector(WORDWIDTH-1 downto 0)
    );
end entity RegisterBank;

architecture rtl of RegisterBank is
    -- Internal FSM Signals
        type ss_t is (res, idl, pc, ww, fd, wr, rd, ld);
        signal ss, ssn : ss_t;
        signal phasef, phasestillf : std_ulogic;
    
    -- SRAM Signals
        signal ms0w0 :  std_ulogic;
        signal ms0a0 :  unsigned(6 downto 0);
        signal ms0i0 :  std_ulogic_vector(7 downto 0);
        signal ms0o0 :  std_ulogic_vector(7 downto 0);

        signal ms0w1 :  std_ulogic;
        signal ms0a1 :  unsigned(6 downto 0);
        signal ms0i1 :  std_ulogic_vector(7 downto 0);
        signal ms0o1 :  std_ulogic_vector(7 downto 0);
        
        signal ms1w0 :  std_ulogic;
        signal ms1a0 :  unsigned(6 downto 0);
        signal ms1i0 :  std_ulogic_vector(7 downto 0);
        signal ms1o0 :  std_ulogic_vector(7 downto 0);

        signal ms1w1 :  std_ulogic;
        signal ms1a1 :  unsigned(6 downto 0);
        signal ms1i1 :  std_ulogic_vector(7 downto 0);
        signal ms1o1 :  std_ulogic_vector(7 downto 0);

        signal ssw :  std_ulogic;
        signal ssa :  unsigned(6 downto 0);
        signal ssi :  std_ulogic_vector(7 downto 0);
        signal sso :  std_ulogic_vector(7 downto 0);
    
    -- Internal SRAM Mux signals
        signal m0w :  std_ulogic;
        signal m0a :  unsigned(WORDWIDTH-1 downto 0);
        signal m0i :  std_ulogic_vector(WORDWIDTH-1 downto 0);
        signal m0o :  std_ulogic_vector(WORDWIDTH-1 downto 0);

        signal m1w :  std_ulogic;
        signal m1a :  unsigned(WORDWIDTH-1 downto 0);
        signal m1i :  std_ulogic_vector(WORDWIDTH-1 downto 0);
        signal m1o :  std_ulogic_vector(WORDWIDTH-1 downto 0);
    
    -- Secondary Interface FFs    
        signal sc, scff : std_ulogic_vector(2 downto 0);
        signal sa, saff : unsigned(WORDWIDTH - 1 downto 0); 
        signal si, siff : std_ulogic_vector(WORDWIDTH - 1 downto 0);
        signal so, soff : std_ulogic_vector(WORDWIDTH - 1 downto 0);
        
        signal isc : std_ulogic_vector(2 downto 0);
        signal isa : unsigned(WORDWIDTH - 1 downto 0); 
        signal isi : std_ulogic_vector(WORDWIDTH - 1 downto 0);
        signal iso : std_ulogic_vector(WORDWIDTH - 1 downto 0);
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

    -- SRAMs
        msram0 : entity work.esram
            generic map(
                IS_DP => true
            )
            port map(
                clk   => clk,
                wren0 => ms0w0,
                addr0 => ms0a0,
                di0   => ms0i0,
                do0   => ms0o0,
                wren1 => ms0w1,
                addr1 => ms0a1,
                di1   => ms0i1,
                do1   => ms0o1
        );
        msram1 : entity work.esram
            generic map(
                IS_DP => true
            )
            port map(
                clk   => clk,
                wren0 => ms1w0,
                addr0 => ms1a0,
                di0   => ms1i0,
                do0   => ms1o0,
                wren1 => ms1w1,
                addr1 => ms1a1,
                di1   => ms1i1,
                do1   => ms1o1
        );
        ssram : entity work.esram
            generic map(
                IS_DP => false
            )
            port map(
                clk   => clk,
                wren0 => ssw,
                addr0 => ssa,
                di0   => ssi,
                do0   => sso,
                wren1 => '0',
                addr1 => (others => '0'),
                di1   => (others => '0'),
                do1   => open
        );
    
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
                when idl => ssn <= pc when (xor mmsc(1 downto 0)) = '1' else idl;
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
        merge0 : entity work.SramMergeIf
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
        merge1 : entity work.SramMergeIf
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
    -- SRAM Phase Arbiter
        arb : process(all)
            variable mmaslice : std_ulogic;
        begin
            -- Defaults
                mmaslice := and addr(WORDWIDTH-1 downto MMIOD);

                m0w <= '0';
                m0a <= (others => '0');
                m0i <= (others => '0');

                m1w <= '0';
                m1a <= (others => '0');
                m1i <= (others => '0');

                mmmc <= "00";
                mmma <= (others => '0');
                mmmi <= (others => '0');

                ssw <= '0';
                ssa <= (others => '0');
                ssi <= (others => '0');

                dout_a <= (others => '0');
                dout_b <= (others => '0');
                dout <= (others => '0');
                iso <= (others => '0');


            case phase.o is
                when a =>
                    m0w <= '0';
                    m0a <= addr_a;
                    m0i <= (others => '0');

                    m1w <= '0';
                    m1a <= addr_b;
                    m1i <= (others => '0');

                    dout_a <= m0o;
                    dout_b <= m1o;
                when e =>
                    if mmaslice = '1' then
                        mmmc <= rw;
                        mmma <= addr(MMIOD-1 downto 0);
                        mmmi <= din;
                        dout <= mmmo;
                    else
                        m0w <= '1' when rw = "01" else '0';
                        m0a <= addr;
                        m0i <= din;
                        dout <= m0o;
                    end if;
                when others => -- d / f
                    if isc(2) = '1' then
                        m0w <= '1' when isc(1 downto 0) = "01" else '0';
                        m0a <= isa;
                        m0i <= isi;
                        iso <= m0o;
                    else
                        ssw <= '1' when isc(1 downto 0) = "01" else '0';
                        ssa <= isa(6 downto 0);
                        ssi <= isi;
                        iso <= sso;
                    end if;
            end case;
        end process arb;
end architecture;