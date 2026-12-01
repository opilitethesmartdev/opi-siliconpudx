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
        
        -- Instruction SRAM access
            ram_en   : out std_ulogic;
            ram_wren : out std_ulogic;
            ram_mask : out std_ulogic_vector(IBWIDTH - 1 downto 0);
            ram_addr : out unsigned(INSTD - 1 downto 0);
            ram_dout : in std_ulogic_vector(IBWIDTH - 1 downto 0);
        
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

        signal advf, adva, adve : std_ulogic;
        signal pf, pa, pe       : std_ulogic;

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
        signal rs_addr_a :  unsigned(REGD-1 downto 0);
        signal rs_addr_b :  unsigned(REGD-1 downto 0);
        signal rs_dout_a :  std_ulogic_vector(WORDWIDTH-1 downto 0);
        signal rs_dout_b :  std_ulogic_vector(WORDWIDTH-1 downto 0);

    -- Instruction bank
        signal ins_cmd      :  std_ulogic_vector(1 downto 0);
        signal ins_addr     :  unsigned(INSTD-1 downto 0);
        signal ins_dout     :  std_ulogic_vector(EMBDWIDTH-1 downto 0);
        signal ins_o        :  inst_rec_t;
    
    -- Program Counter If
        signal pc_cmd   :  std_ulogic_vector(1 downto 0);
        signal pc_ovr   :  unsigned(INSTD-1 downto 0);
        signal pc_out   :  unsigned(INSTD-1 downto 0);

    -- Address Resolution If
        signal arif_en     :  std_ulogic;
        signal arif_rst    :  std_ulogic;
        signal arif_ins_o  :  inst_rec_t;

    -- Execution Unit
        signal exu_en       :  std_ulogic;
        signal exu_ins_addr :  unsigned(INSTD-1 downto 0);

    -- Accumulator If
        signal acc_rw  :  std_ulogic_vector(1 downto 0);
        signal acc_di  :  std_ulogic_vector(WORDWIDTH-1 downto 0);
        signal acc_do  :  std_ulogic_vector(WORDWIDTH-1 downto 0);

    -- MMIO        
        signal mm_d : std_ulogic_vector(2**MMIOD-1 downto 0) := x"0001";
    
    -- Serial Instruction If
        signal ten :  std_ulogic;
        signal doe :  std_ulogic_vector(SM_W-1 downto 0);
        signal dmo :  std_ulogic_vector(SM_W-1 downto 0);
        signal dmi :  std_ulogic_vector(SM_W-1 downto 0);
        signal pre :  std_ulogic;
        signal sta :  std_ulogic;
        signal cpc :  unsigned(INSTD-1 downto 0);
        signal ins :  inst_rec_t;


begin
    -- Low level entities
        arif_rstedge : entity work.edgend
            generic map(
                polarity => "rising"
            )
            port map(
                clk => clk,
                i   => en,
                o   => arif_rst
        );


    -- State Entities
        phaseif : entity work.FSMPhaseIf
            generic map(
                CW    => 3,
                LEN_F => 5,
                LEN_A => 5,
                LEN_E => 5
            )
            port map(
                clk => clk,
                rst => rst,
                en  => en,
                p   => p
            );
        pf <= '1' when p.o = f else '0';
        pa <= '1' when p.o = a else '0';
        pe <= '1' when p.o = e else '0';
        
        advf <= p.adv and pe;
        adva <= p.adv and pf;
        adve <= p.adv and pa;


    -- Bank Entities
        regb : entity work.RegisterBank
            port map(
                clk    => clk,
                rst    => rst,
                cmd    => reg_cmd,
                addr   => reg_addr,
                din    => reg_i,
                dout   => reg_o,
                rd_a   => rs_rd_a,
                rd_b   => rs_rd_b,
                addr_a => rs_addr_a,
                addr_b => rs_addr_b,
                dout_a => rs_dout_a,
                dout_b => rs_dout_b,
                mm_i   => mm_i,
                mm_o   => mm_o,
                mm_d   => mm_d
        );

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
                sel        => en,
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
                flag   => o,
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
                pre => pre,
                sta => sta,
                cpc => cpc,
                ins => ins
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
                insb_rden => ins_cmd(0),
                insb_addr => exu_ins_addr,
                insb_dout => ins_dout,
                acc_rw    => acc_rw,
                acc_di    => acc_di,
                acc_do    => acc_do,
                ins_i     => arif_ins_o
        );


    -- Processes
    c_n <= not clk;
    -- Logic

    ins_cmd(1) <= en;
    ins_addr <= pc_out when ins_cmd(0) = '0' else exu_ins_addr;

    arif_en <= adva or pa;

    exu_en <= pe;-- or adve;
end architecture rtl;