----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	Processor toplevel
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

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
            mm_o : out reg_array_t(0 to 2**MMIOD-1);
            
        -- Mock output (prevents instruction architecture from being optimized away at synthesis)
            instruction : out std_ulogic
    );

end entity toplevel;

architecture rtl of toplevel is
    -- State control signals
        signal err : std_ulogic;
        signal s  : clk_rec_t; -- slow clock

    -- Register bank source
        signal reg_err    :  std_ulogic;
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
        signal ins_sta      :  std_ulogic_vector(1 downto 0);
        signal ins_cmd      :  std_ulogic_vector(1 downto 0);
        signal ins_addr     :  unsigned(INSTD-1 downto 0);
        signal ins_dout     :  std_ulogic_vector(EMBDWIDTH-1 downto 0);
        signal ins_o        :  inst_rec_t;
    
    -- Program Counter If
        signal pcif_en  :  std_ulogic;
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
        signal mm_d : std_ulogic_vector(2**MMIOD-1 downto 0) := x"8000";

begin
    -- Low level entities
        pcif_shift : entity work.n_shift1b
            generic map( DELAY => 1 )
            port map(
                clk => clk,
                rst => rst,
                i   => s.advp,
                o   => pcif_en
        );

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
        clkif : entity work.ClockIf
            port map(
                clki => clk,
                rst  => rst,
                en   => en,
                clko => s
        );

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

        instb : entity work.InstructionBankIf
            port map(
                clk      => clk,
                rst      => rst,
                ena      => s.en,
                o        => ins_sta,
                cmd      => ins_cmd,
                addr     => ins_addr,
                dout     => ins_dout,
                inst     => ins_o,
                ram_en   => ram_en,
                ram_wren => ram_wren,
                ram_mask => ram_mask,
                ram_addr => ram_addr,
                ram_dout => ram_dout
        );

        accif : entity work.AccumulatorIf
            port map(
                clk => clk,
                rst => rst,
                rw  => acc_rw,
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
                rd_a   => rs_rd_a,
                rd_b   => rs_rd_b,
                addr_a => rs_addr_a,
                addr_b => rs_addr_b,
                din_a  => rs_dout_a,
                din_b  => rs_dout_b,
                ins_i  => ins_o,
                ins_o  => arif_ins_o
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
                clk       => s.i_n,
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
    -- Logic
    err <= reg_err or ins_sta(0);
    o <= ins_sta(1) & err;

    ins_cmd(1) <= en;
    ins_addr <= pc_out when ins_cmd(0) = '0' else exu_ins_addr;

    arif_en <= s.advp or s.o;

    exu_en <= s.en and (s.o_n or s.advn);

    
    instruction <=( or inst2v(arif_ins_o)) or (or rm_o);
end architecture rtl;