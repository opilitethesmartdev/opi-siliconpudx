----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	Serial Memory Slave Interface
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.sm_pkg.all;
use work.core_pkg.all;
use work.psram_pkg.all;
use work.instruction_pkg.all;

entity PSRAMIf is
    port (
        clk : in std_ulogic;
        rst : in std_ulogic;

        en   : in  std_ulogic;
        wren : in  std_ulogic;
        addr : in  unsigned(PS_AW - 1 downto 0);
        mask : in  std_ulogic_vector(PS_DW - 1 downto 0);
        din  : in  std_ulogic_vector(PS_DW - 1 downto 0);
        dout : out std_ulogic_vector(PS_DW - 1 downto 0)
    );
end entity PSRAMIf;

architecture rtl of PSRAMIf is
    -- Components
        component UHS_PSRAM_Memory_Interface_Top
            port (
                clk: in std_logic;
                memory_clk: in std_logic;
                memory_clk_p: in std_logic;
                rst_n: in std_logic;
                pll_lock: in std_logic;
                O_apsram_ck: out std_logic_vector(2 downto 0);
                O_apsram_ck_n: out std_logic_vector(2 downto 0);
                IO_apsram_dq: inout std_logic_vector(23 downto 0);
                IO_apsram_dqs: inout std_logic_vector(2 downto 0);
                O_apsram_cs_n: out std_logic_vector(2 downto 0);
                O_apsram_dm: out std_logic_vector(2 downto 0);
                wr_data: in std_logic_vector(95 downto 0);
                wr_en: in std_logic;
                rd_data: out std_logic_vector(95 downto 0);
                rd_data_valid: out std_logic;
                addr: in std_logic_vector(21 downto 0);
                cmd: in std_logic;
                cmd_en: in std_logic;
                init_calib: out std_logic;
                clk_out: out std_logic;
                data_mask: in std_logic_vector(11 downto 0);
                burst_num: in std_logic_vector(9 downto 0);
                cmd_rdy: out std_logic
            );
        end component;
        component gowin_pll
            port (
                clkout: out std_logic;
                lock: out std_logic;
                clkoutp: out std_logic;
                clkin: in std_logic
            );
        end component;
    -- Signals
        -- PLL signals
            signal clk_mem   : std_ulogic := '0';
            signal clk_mem_p : std_ulogic := '0';
            signal pll_lock  :  std_logic;
        -- PSRAM signals
            signal rst_n         :  std_logic;
            
            signal O_apsram_ck   :  std_logic_vector(2 downto 0);
            signal O_apsram_ck_n :  std_logic_vector(2 downto 0);
            signal IO_apsram_dq  :  std_logic_vector(23 downto 0);
            signal IO_apsram_dqs :  std_logic_vector(2 downto 0);
            signal O_apsram_cs_n :  std_logic_vector(2 downto 0);
            signal O_apsram_dm   :  std_logic_vector(2 downto 0);

            signal ram_q     :  std_logic_vector(95 downto 0);
            signal ram_wr    :  std_logic;
            signal ram_d     :  std_logic_vector(95 downto 0);
            signal ram_dv    :  std_logic;
            signal ram_addr  :  std_logic_vector(21 downto 0);
            signal ram_en    :  std_logic;
            signal ram_cmd   :  std_logic;
            signal ram_av    :  std_logic;
            signal ram_mask  :  std_logic_vector(11 downto 0);
            signal ram_burst :  std_logic_vector(9 downto 0);
            signal ram_rdy   :  std_logic;
            

begin
    -- PLL
        pll: gowin_pll
            port map (
                clkout => clk_mem,
                lock => pll_lock,
                clkoutp => clk_mem_p,
                clkin => clk
            );
    -- PSRAM instantiation
        i_UHS_PSRAM_Memory_Interface_Top : UHS_PSRAM_Memory_Interface_Top
            port map(
                clk           => clk,
                memory_clk    => clk_mem,
                memory_clk_p  => clk_mem_p,
                rst_n         => rst_n,
                pll_lock      => pll_lock,
                O_apsram_ck   => O_apsram_ck,
                O_apsram_ck_n => O_apsram_ck_n,
                IO_apsram_dq  => IO_apsram_dq,
                IO_apsram_dqs => IO_apsram_dqs,
                O_apsram_cs_n => O_apsram_cs_n,
                O_apsram_dm   => O_apsram_dm,
                wr_data       => ram_q,
                wr_en         => ram_wr,
                rd_data       => ram_d,
                rd_data_valid => ram_dv,
                addr          => ram_addr,
                cmd           => ram_cmd,
                cmd_en        => ram_en,
                init_calib    => ram_av,
                clk_out       => open,
                data_mask     => ram_mask,
                burst_num     => ram_burst,
                cmd_rdy       => ram_rdy
        );
    
    -- Processes
        mask_comb : process(mask, pll_lock)
        begin
            if pll_lock = '1' then
                for i in 0 to PS_DW/2-1 loop
                    ram_mask(i) <= mask(i*2) or mask(i*2+1);
                end loop;
            end if;
        end process;
        
    -- Combinatorial logic
    rst_n <= not rst;
    
    
end architecture rtl;