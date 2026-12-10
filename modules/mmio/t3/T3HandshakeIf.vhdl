----------------------------------------------------------------------------
-- Project		:	OPI-SiliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	Handshake Interface for TTT
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity T3HandshakeIf is
    port (
        clk : in std_ulogic;
        rst : in std_ulogic;

        -- Master interface
        mx : in std_ulogic_vector(WORDWIDTH-1 downto 0);
        ma : in std_ulogic_vector(WORDWIDTH-1 downto 0);
        mb : in std_ulogic_vector(WORDWIDTH-1 downto 0);
        mp : in  std_ulogic;

        mq : out std_ulogic_vector(WORDWIDTH-1 downto 0);
        mu : out std_ulogic;
        
        -- Slave interface
        sx : out std_ulogic_vector(WORDWIDTH-1 downto 0);
        sa : out std_ulogic_vector(WORDWIDTH-1 downto 0);
        sb : out std_ulogic_vector(WORDWIDTH-1 downto 0);
        sq : in  std_ulogic_vector(WORDWIDTH-1 downto 0);

        mh : out std_ulogic;
        sh : in  std_ulogic
        
    );
end entity T3HandshakeIf;
architecture rtl of T3HandshakeIf is
    -- FSM Signals
        type ms_t is (mr, idl, was);
        signal m_s, msn : ms_t;
        type ss_t is (sr, idl, ld, ack, int);
        signal ss, ssn : ss_t;
    
    -- FF Signals
        signal ix, ixff : std_ulogic_vector(WORDWIDTH-1 downto 0);
        signal ia, iaff : std_ulogic_vector(WORDWIDTH-1 downto 0);
        signal ib, ibff : std_ulogic_vector(WORDWIDTH-1 downto 0);
        signal iq, iqff : std_ulogic_vector(WORDWIDTH-1 downto 0);

    -- Share signals
        signal mhs, mhm : std_ulogic;
begin
    -- Master-out FSM
        mff: process(rst, clk)
        begin
            if rst = '1' then
                m_s <= mr;

                ixff <= (others => '0');
                iaff <= (others => '0');
                ibff <= (others => '0');
            elsif rising_edge(clk) then
                m_s <= msn;

                ixff <= ix;
                iaff <= ia;
                ibff <= ib;
            end if;
        end process mff;
        
        mfsm: process(all)
        begin
            case m_s is
                when mr => msn <= idl;
                when idl => msn <= was when mp = '1' else idl;
                when was => msn <= mr when sh = '1' else was;
                when others => msn <= m_s;
            end case;
        end process mfsm;
        
        mainm: process(all)
        begin
            ix <= ixff;
            ia <= iaff;
            ib <= ibff;

            mhm <= '0';
            sx <= (others => '0');
            sa <= (others => '0');
            sb <= (others => '0');

            case m_s is
                when mr =>
                    ix <= (others => '0');
                    ia <= (others => '0');
                    ib <= (others => '0');
                when idl =>
                    ix <= mx;
                    ia <= ma;
                    ib <= mb;
                when was =>
                    mhm <= '1';
                    sx <= ixff;
                    sa <= iaff;
                    sb <= ibff;
                when others =>
            end case;
        end process mainm;

    -- Slave-out FSM
        sff: process(rst, clk)
        begin
            if rst = '1' then
                ss <= sr;

                iqff <= (others => '0');
            elsif rising_edge(clk) then
                ss <= ssn;

                iqff <= iq;
            end if;
        end process sff;
        
        sfsm: process(all)
        begin
            case ss is
                when sr => ssn <= idl;
                when idl => ssn <= ld when sh = '1' else idl;
                when ld  => ssn <= ack;
                when ack => ssn <= int when sh = '0' else ack;
                when int => ssn <= sr;
                when others => ssn <= ss;
            end case;
        end process sfsm;
        
        mains: process(all)
        begin
            iq <= iqff;

            mhs <= '0';
            mu  <= '0';
            mq  <= (others => '0');

            case ss is
                when sr =>
                    iq <= (others => '0');
                when idl =>
                when ld =>
                    iq <= sq;
                when ack =>
                    mhs <= '1';
                when int =>
                    mu <= '1';
                    mq <= iqff;
                when others =>
            end case;
        end process mains;
    
    -- Combinatorial logic
        mh <= mhm or mhs;
end architecture rtl;