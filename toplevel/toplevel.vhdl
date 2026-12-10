----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	Processor toplevel
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.sm_pkg.all;
use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity toplevel is
    port(
        -- Fundamental signals
            clk : in std_ulogic;
            rst : in std_ulogic;
            en : in  std_ulogic; -- [en] 
            o  : out std_ulogic_vector(1 downto 0); -- [done][err]

        -- Memory Interface
            ten  : out std_ulogic;
            doe  : out std_ulogic_vector(SM_W - 1 downto 0);
            dmo  : out std_ulogic_vector(SM_W - 1 downto 0);
            dmi  : in std_ulogic_vector(SM_W - 1 downto 0);
        
        -- Register bank external access
            re_cmd  : in std_ulogic_vector(1 downto 0);
            re_addr : in unsigned(WORDWIDTH-1 downto 0);
            re_i : in  std_ulogic_vector(WORDWIDTH-1 downto 0);
            re_o : out std_ulogic_vector(WORDWIDTH-1 downto 0);

        -- MMIO
            mmoi : in  reg_array_t(0 to 2**MMIOD-1);
            mmoo : out reg_array_t(0 to 2**MMIOD-1);
            muoi : in  std_ulogic_vector(2**MMIOD-1 downto 0);
            muoo : out std_ulogic_vector(2**MMIOD-1 downto 0);
        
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

end entity toplevel;

architecture rtl of toplevel is
    -- State control signals
        signal c_n      : std_ulogic;
        signal p        : phase_rec_t;

        signal advf, adva, adve : std_ulogic;
        signal pf, pa, pe       : std_ulogic;
        
        signal enre, enrst, ena, enu :  std_ulogic;

    -- Register bank (mirror mode) master
        signal reg_cmd  :  std_ulogic_vector(1 downto 0);
        signal reg_addr :  unsigned(WORDWIDTH-1 downto 0);
        signal reg_i    :  std_ulogic_vector(WORDWIDTH-1 downto 0);
        signal reg_o    :  std_ulogic_vector(WORDWIDTH-1 downto 0);
    -- Register bank (mirror mode) internal
        signal rm_cmd  :  std_ulogic_vector(1 downto 0);
        signal rm_addr :  unsigned(WORDWIDTH-1 downto 0);
        signal rm_i    :  std_ulogic_vector(WORDWIDTH-1 downto 0);
        signal rm_o    :  std_ulogic_vector(WORDWIDTH-1 downto 0);
    -- Register bank (parallel mode)
        signal rp_addr_a :  unsigned(WORDWIDTH-1 downto 0);
        signal rp_addr_b :  unsigned(WORDWIDTH-1 downto 0);
        signal rp_dout_a :  std_ulogic_vector(WORDWIDTH-1 downto 0);
        signal rp_dout_b :  std_ulogic_vector(WORDWIDTH-1 downto 0);

    -- Program Counter If
        signal pc_cmd   :  std_ulogic_vector(1 downto 0);
        signal pc_ovr   :  unsigned(INSTD-1 downto 0);
        signal pc_out   :  unsigned(INSTD-1 downto 0);

    -- Address Resolution If
        signal flag : std_ulogic_vector(1 downto 0);
        signal arif_en  :  std_ulogic;
        signal arif_rst :  std_ulogic;
        signal arif_ins_o :  inst_rec_t;

    -- Execution Unit
        signal exu_en       :  std_ulogic;

    -- Serial Instruction If
        signal ins_o        :  inst_rec_t;
        signal sif_pre :  std_ulogic;

    -- MMIO Signals
        signal mmmc   :  std_ulogic_vector(1 downto 0);
        signal mmma   :  unsigned(MMIOD-1 downto 0);
        signal mmmi   :  std_ulogic_vector(WORDWIDTH-1 downto 0);
        signal mmmo   :  std_ulogic_vector(WORDWIDTH-1 downto 0);

        signal mmii :  reg_array_t(0 to 2**MMIOD-1);
        signal mmio :  reg_array_t(0 to 2**MMIOD-1);
        signal mmui :  std_ulogic_vector(2**MMIOD-1 downto 0);
        signal mmuo :  std_ulogic_vector(2**MMIOD-1 downto 0);
  
begin
    -- Signal primitives
        enedge : entity work.edgendr
            generic map(
                polarity => "rising"
            )
            port map(
                clk => clk,
                rst => rst,
                i   => en,
                o   => enre
        );

        enff : entity work.sr_ff
            port map(
                clk => clk,
                s   => enre,
                r   => enrst,
                o   => ena
        ); enrst <= (or flag) or rst;

        o_dff : entity work.den_ffn
            generic map(
                W => 2
            )
            port map(
                clk => clk,
                rst => rst,
                en  => ena,
                i   => flag,
                o   => o
        );
        enfedge : entity work.edgendr
            generic map(
                polarity => "dual"
            )
            port map(
                clk => clk,
                rst => rst,
                i   => ena,
                o   => enu
        );

    -- State Entities
        phaseif : entity work.FSMPhaseIf
            generic map(
                CW    => 3,
                LEN_F => 6,
                LEN_A => 5,
                LEN_E => 4
            )
            port map(
                clk => clk,
                rst => rst,
                en  => ena,
                p   => p
            );
        pf <= '1' when p.o = f else '0';
        pa <= '1' when p.o = a else '0';
        pe <= '1' when p.o = e else '0';
        
        advf <= (p.adv and pe) or enre;
        adva <= p.adv and pf;
        adve <= p.adv and pa;


    -- Bank Entities
        regb : entity work.RegisterBank
            port map(
                clk    => clk,
                rst    => rst,
                phase  => p,
                rotate => mmuo(MM_A_MSL),
                rw     => reg_cmd,
                addr   => reg_addr,
                din    => reg_i,
                dout   => reg_o,
                addr_a => rp_addr_a,
                dout_a => rp_dout_a,
                addr_b => rp_addr_b,
                dout_b => rp_dout_b,
                mmsc   => mmio(MM_A_RSC)(2 downto 0),
                mmsa   => unsigned(mmio(MM_A_RSA)),
                mmsi   => mmio(MM_A_RSI),
                mmso   => mmii(MM_A_RSO),
                mmsu   => mmui(MM_A_RSO),
                mmmc   => mmmc,
                mmma   => mmma,
                mmmi   => mmmi,
                mmmo   => mmmo,
                    ms0w0  => ms0w0,
                    ms0a0  => ms0a0,
                    ms0i0  => ms0i0,
                    ms0o0  => ms0o0,
                    ms0w1  => ms0w1,
                    ms0a1  => ms0a1,
                    ms0i1  => ms0i1,
                    ms0o1  => ms0o1,
                    ms1w0  => ms1w0,
                    ms1a0  => ms1a0,
                    ms1i0  => ms1i0,
                    ms1o0  => ms1o0,
                    ms1w1  => ms1w1,
                    ms1a1  => ms1a1,
                    ms1i1  => ms1i1,
                    ms1o1  => ms1o1,
                    ss0w0  => ss0w0,
                    ss0a0  => ss0a0,
                    ss0i0  => ss0i0,
                    ss0o0  => ss0o0,
                    ss0w1  => ss0w1,
                    ss0a1  => ss0a1,
                    ss0i1  => ss0i1,
                    ss0o1  => ss0o1,
                    ss1w0  => ss1w0,
                    ss1a0  => ss1a0,
                    ss1i0  => ss1i0,
                    ss1o0  => ss1o0,
                    ss1w1  => ss1w1,
                    ss1a1  => ss1a1,
                    ss1i1  => ss1i1,
                    ss1o1  => ss1o1
            );


    -- Multiplexers
        regb_mux : entity work.RegBankMuxIf
            port map(
                sel        => ena,
                reg_cmd    => reg_cmd,
                reg_addr   => reg_addr,
                reg_i      => reg_i,
                reg_o      => reg_o,
                reg_0_cmd  => re_cmd, 
                reg_0_addr => re_addr,
                reg_0_i    => re_i,
                reg_0_o    => re_o,
                reg_1_cmd  => rm_cmd,
                reg_1_addr => rm_addr,
                reg_1_i    => rm_i,
                reg_1_o    => rm_o
        );
    -- MMIO
        -- Bank
            mmiob : entity work.MMIOBankIf
                port map(
                    clk  => clk,
                    rst  => rst,
                    rw   => mmmc,
                    addr => mmma,
                    mmmi => mmmi,
                    mmmo => mmmo,
                    mm_i => mmii,
                    mmui => mmui,
                    mm_o => mmio,
                    mmuo => mmuo
            );
        -- Border Assignments
            -- GPSMI
                gpsmii : for i in 0 to MM_A_GPSMII'length-1 generate
                    mmii(MM_A_GPSMII(i)) <= mmoi(MM_A_GPSMII(i));
                    mmui(MM_A_GPSMII(i)) <= muoi(MM_A_GPSMII(i));
                end generate;

                gpsmio : for i in 0 to MM_A_GPSMIO'length-1 generate
                    mmoo(MM_A_GPSMIO(i)) <= mmio(MM_A_GPSMIO(i));
                    muoo(MM_A_GPSMIO(i)) <= mmuo(MM_A_GPSMIO(i));
                end generate;

            -- T3
                mmoo(MM_A_T3A) <= mmio(MM_A_T3A);
                muoo(MM_A_T3A) <= mmuo(MM_A_T3A);
                mmoo(MM_A_T3B) <= mmio(MM_A_T3B);
                muoo(MM_A_T3B) <= mmuo(MM_A_T3B);

                mmii(MM_A_T3Q) <= mmoi(MM_A_T3Q);
                mmui(MM_A_T3Q) <= muoi(MM_A_T3Q);

            -- UART
                uart : for i in 0 to MM_A_UXO'length-1 generate
                    mmoo(MM_A_UXO(i)) <= mmio(MM_A_UXO(i));
                    muoo(MM_A_UXO(i)) <= mmuo(MM_A_UXO(i));
                end generate uart;

                mmii(MM_A_URX) <= mmoi(MM_A_URX);
                mmui(MM_A_URX) <= muoi(MM_A_URX);

            -- STATUS
                mmoo(MM_A_STM) <= mmio(MM_A_STM);
                muoo(MM_A_STM) <= mmuo(MM_A_STM);

                mmii(MM_A_STP)(WORDWIDTH-1 downto 2) 
                    <= mmoi(MM_A_STP)(WORDWIDTH-1 downto 2);
                mmui(MM_A_STP) <= muoi(MM_A_STP) or enu;
        -- Memory Mapped Modules
            bitwise_mmm : entity work.BitwiseOperationsEngine
                port map(
                    clk  => clk,
                    rst  => rst,
                    mmmu => mmuo(MM_A_BPX),
                    mmsu => mmui(MM_A_BPO),
                    mmmx => mmio(MM_A_BPX),
                    mmma => mmio(MM_A_BPA),
                    mmmb => mmio(MM_A_BPB),
                    mmmq => mmii(MM_A_BPO)
            );

            hdiv_mmm : entity work.HardwareDivisionIf
                port map(
                    clk  => clk,
                    rst  => rst,
                    mmmu => mmui(MM_A_DVB),
                    mmma => mmio(MM_A_DVA),
                    mmmb => mmio(MM_A_DVB),
                    mmmr => mmii(MM_A_DVR),
                    mmmo => mmii(MM_A_DVO),
                    msur => mmui(MM_A_DVR),
                    msuo => mmui(MM_A_DVO)
            );

        -- Status registers
            mmii(MM_A_STP)(1 downto 0) <= o;

    
    -- Address Resolution
        arif : entity work.AddressResolutionIf
            port map(
                clk    => clk,
                rst    => arif_rst,
                en     => arif_en,
                flag   => flag,
                addr_a => rp_addr_a,
                addr_b => rp_addr_b,
                din_a  => rp_dout_a,
                din_b  => rp_dout_b,
                ins_i  => ins_o,
                ins_o  => arif_ins_o
        );

    -- Instruction Memory Interface
        smif : entity work.SerialInstructionIf
            port map(
                clk => clk,
                rst => rst,
                ten => ten,
                doe => doe,
                dmo => dmo,
                dmi => dmi,
                pre => sif_pre,
                sta => advf,
                cpc => pc_out,
                ins => ins_o
        );

    -- Main Entities
        pcif : entity work.ProgramCounterIf
            port map(
                clk => clk,
                rst => rst,
                cmd => pc_cmd,
                ovr => pc_ovr,
                pc  => pc_out
        );

        exu : entity work.ExecutionUnit
            port map(
                clk       => clk,
                rst       => rst,
                en        => exu_en,
                pc_cmd    => pc_cmd,
                pc_ovr    => pc_ovr,
                reg_cmd   => rm_cmd,
                reg_addr  => rm_addr,
                reg_din   => rm_i,
                reg_dout  => rm_o,
                ins_i     => arif_ins_o
        );


    -- Logic
        c_n <= not clk;

        arif_en <= adva or pa;
        arif_rst <= rst or enre;

        exu_en <= pe;-- or adve;

        sif_pre <= (or pc_cmd) or adve;
end architecture rtl;