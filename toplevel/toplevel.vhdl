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
        
        -- Debug signals
            --pc_dbg   :  unsigned(INSTD-1 downto 0);
        
        -- MMIO
            mm_i : in  reg_array_t(0 to 2**MMIOD-1);
            mm_o : out reg_array_t(0 to 2**MMIOD-1)
    );

end entity toplevel;

architecture rtl of toplevel is
    -- State control signals
        signal c_n      : std_ulogic; -- negative clock
        signal p        : phase_rec_t;

        signal flag : std_ulogic_vector(1 downto 0);
        --signal frst : std_ulogic;

        signal advf, adva, adve : std_ulogic;
        signal pf, pa, pe       : std_ulogic;
        
        signal enre, enrst, ena :  std_ulogic;

    -- Register bank source
        signal reg_cmd    :  std_ulogic_vector(1 downto 0);
        signal reg_addr   :  unsigned(WORDWIDTH-1 downto 0);
        signal reg_i    :  std_ulogic_vector(WORDWIDTH-1 downto 0);
        signal reg_o   :  std_ulogic_vector(WORDWIDTH-1 downto 0);

    -- Register bank (mirror mode)
        signal rm_cmd  :  std_ulogic_vector(1 downto 0);
        signal rm_addr :  unsigned(WORDWIDTH-1 downto 0);
        signal rm_i    :  std_ulogic_vector(WORDWIDTH-1 downto 0);
        signal rm_o    :  std_ulogic_vector(WORDWIDTH-1 downto 0);
    -- Register bank (singular mode)
        signal rs_rd_a   :  std_ulogic;
        signal rs_rd_b   :  std_ulogic;
        signal rs_addr_a :  unsigned(WORDWIDTH-1 downto 0);
        signal rs_addr_b :  unsigned(WORDWIDTH-1 downto 0);
        signal rs_dout_a :  std_ulogic_vector(WORDWIDTH-1 downto 0);
        signal rs_dout_b :  std_ulogic_vector(WORDWIDTH-1 downto 0);

    -- Instruction bank
        signal ins_o        :  inst_rec_t;
    
    -- Program Counter If
        signal pc_cmd   :  std_ulogic_vector(1 downto 0);
        signal pc_ovr   :  unsigned(INSTD-1 downto 0);
        signal pc_out   :  unsigned(INSTD-1 downto 0);

    -- Address Resolution If
        signal arif_en    :  std_ulogic;
        signal arif_rst   :  std_ulogic;
        signal arif_ins_o :  inst_rec_t;

    -- Execution Unit
        signal exu_en       :  std_ulogic;

    -- Accumulator If
        signal acc_rw  :  std_ulogic_vector(1 downto 0);
        signal acc_di  :  std_ulogic_vector(WORDWIDTH-1 downto 0);
        signal acc_do  :  std_ulogic_vector(WORDWIDTH-1 downto 0);
    
    -- Serial Instruction If
        signal sif_pre :  std_ulogic;

    -- MMIO     
    signal mm_n : std_ulogic_vector(2**MMIOD-1 downto 0);   -- new data in
    signal mm_u : std_ulogic_vector(2**MMIOD-1 downto 0);   -- new data out
    constant mm_d : std_ulogic_vector(0 to 2**MMIOD-1)
                  --:= "0000 0111 1111 1111 
                  --    1110 1110 1111 1110 
                  --    1111 1110 0000 0111 
                  --    1110 0000 1100 1111";
                  := x"0EFF_77F7_F70E_703F";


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
        ); --frst <= rst or enre;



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
        --regb : entity work.RegisterBank
        --    port map(
        --        clk    => clk,
        --        rst    => rst,
        --        cmd    => reg_cmd,
        --        addr   => reg_addr,
        --        din    => reg_i,
        --        dout   => reg_o,
        --        rd_a   => rs_rd_a,
        --        rd_b   => rs_rd_b,
        --        addr_a => rs_addr_a,
        --        addr_b => rs_addr_b,
        --        dout_a => rs_dout_a,
        --        dout_b => rs_dout_b,
        --        mm_i   => mm_i,
        --        mm_o   => mm_o,
        --        mm_u   => mm_u,
        --        mm_n   => mm_n,
        --        mm_d   => mm_d
        --);

        accif : entity work.AccumulatorIf
            port map(
                clk => clk,
                rst => rst,
                rw   => acc_rw,
                d_i  => acc_di,
                d_o  => acc_do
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
    
    -- Address Resolution
        arif : entity work.AddressResolutionIf
            port map(
                clk    => clk,
                rst    => arif_rst,
                en     => arif_en,
                flag   => flag,
                rd_a   => rs_rd_a,
                rd_b   => rs_rd_b,
                addr_a => rs_addr_a,
                addr_b => rs_addr_b,
                din_a  => rs_dout_a,
                din_b  => rs_dout_b,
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
                acc_rw    => acc_rw,
                acc_di    => acc_di,
                acc_do    => acc_do,
                ins_i     => arif_ins_o
        );


    -- Logic
    c_n <= not clk;

    arif_en <= adva or pa;
    arif_rst <= rst or enre;

    exu_en <= pe;-- or adve;

    sif_pre <= (or pc_cmd) or adve;
end architecture rtl;