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

        mask : in  psram_mask_t;
        din  : in  psram_burst_t;

        data_rdy : out std_ulogic;
        dout : out psram_burst_t
    );
end entity PSRAMIf;

architecture rtl of PSRAMIf is
    -- Components
        component PSRAM_Memory_Interface_HS_Top
            port (
                clk: in std_logic;
                memory_clk: in std_logic;
                pll_lock: in std_logic;
                rst_n: in std_logic;
                O_psram_ck: out std_logic_vector(0 downto 0);
                O_psram_ck_n: out std_logic_vector(0 downto 0);
                IO_psram_dq: inout std_logic_vector(7 downto 0);
                IO_psram_rwds: inout std_logic_vector(0 downto 0);
                O_psram_cs_n: out std_logic_vector(0 downto 0);
                O_psram_reset_n: out std_logic_vector(0 downto 0);
                wr_data: in std_logic_vector(31 downto 0);
                rd_data: out std_logic_vector(31 downto 0);
                rd_data_valid: out std_logic;
                addr: in std_logic_vector(20 downto 0);
                cmd: in std_logic;
                cmd_en: in std_logic;
                init_calib: out std_logic;
                clk_out: out std_logic;
                data_mask: in std_logic_vector(3 downto 0)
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
            signal rst_n : std_logic;
            signal clk_i : std_ulogic;
            signal O_psram_ck    : std_logic_vector(0 downto 0);
            signal O_psram_ck_n  : std_logic_vector(0 downto 0);
            signal IO_psram_dq   : std_logic_vector(7 downto 0);
            signal IO_psram_rwds : std_logic_vector(0 downto 0);
            signal O_psram_cs_n  : std_logic_vector(0 downto 0);
            signal O_psram_rst_n : std_logic_vector(0 downto 0);
            signal ram_q  :  std_logic_vector(31 downto 0);
            signal ram_d  :  std_logic_vector(31 downto 0);
            signal ram_dv :  std_logic;
            signal ram_addr :  std_logic_vector(20 downto 0);
            signal ram_mask :  std_logic_vector(3 downto 0);
            signal ram_wr :  std_logic;
            signal ram_en :  std_logic;
            signal ram_cf :  std_logic;
        -- Internal signals
            signal enfe : std_ulogic;
            signal fin, find : std_ulogic;
        
        -- Buffers
            signal rdbufn, rdbuf : psram_burst_t;
            signal di, diff : psram_burst_t;
            signal do, doff : psram_burst_t;
            signal dm, dmff : psram_mask_t;
            signal ad, adff : unsigned(PS_AW - 1 downto 0);
        
        -- FSM Signals
            type s_t is (res, idl, req, wr, rf, ra, rl, o);
            signal s, sn : s_t;
        
        -- FSM Counter signals
            signal cw, cwff : unsigned(PS_BURST_LEN downto 0); -- leave a bit of headroom
            signal cr, crff : unsigned(PS_BURST_LEN downto 0);
begin
    -- PLL
        pll: gowin_pll
            port map (
                clkout => clk_mem,
                lock => pll_lock,
                clkoutp => clk_mem_p,
                clkin => clk
            );
    -- PSRAM
        psram: PSRAM_Memory_Interface_HS_Top
            port map (
                clk => clk,
                memory_clk => clk_mem,
                pll_lock => pll_lock,
                rst_n => rst_n,
                O_psram_ck => O_psram_ck,
                O_psram_ck_n => O_psram_ck_n,
                IO_psram_dq => IO_psram_dq,
                IO_psram_rwds => IO_psram_rwds,
                O_psram_cs_n => O_psram_cs_n,
                O_psram_reset_n => O_psram_rst_n,
                wr_data => ram_q,
                rd_data => ram_d,
                rd_data_valid => ram_dv,
                addr => ram_addr,
                cmd => ram_wr,
                cmd_en => ram_en,
                init_calib => ram_cf,
                clk_out => clk_i,
                data_mask => ram_mask
            );
    
    -- Signal Primitives
        enedge : entity work.edgendr
            generic map(
                polarity => "rising"
            )
            port map(
                clk => clk_i,
                rst => rst,
                i   => en,
                o   => enfe
            );
    
    -- Logic-side Process
        seq: process(rst, clk)
        begin            
            if rst = '1' then
                find <= '0';
                dout <= (others => (others => '0'));
                data_rdy <= '0';
            elsif rising_edge(clk) then
                if fin = '1' then
                    find <= '1';

                    data_rdy <= '0';
                    dout <= rdbuf;
                else
                    find <= '0';

                    data_rdy <= '0';
                    dout <= (others => (others => '0'));
                end if;
            end if;
        end process seq;

    -- FSM Processes
        ff: process(rst, clk_i)
        begin
            if rst = '1' then
                s <= res;

                cwff <= (others => '0');
                crff <= (others => '0');
                rdbuf <= (others => (others => '0'));
                
                diff <= (others => (others => '0'));
                doff <= (others => (others => '0'));
                dmff <= (others => (others => '0'));
                adff <= (others => '0');
            elsif rising_edge(clk_i) then
                s <= sn;
                cwff <= cw;
                crff <= cr;
                rdbuf <= rdbufn;
                
                diff <= di;
                doff <= do;
                dmff <= dm;
                adff <= ad;
            end if;
        end process ff;
        
        fsm: process(all)
        begin
            case s is
                when res => sn <= idl;
                when idl => sn <= wr when (en and wren and ram_cf) = '1'
                             else rf when (en and (not wren) and ram_cf) = '1'
                             else idl;
                when wr =>  sn <= res when cwff = PS_BURST_LEN-1 else wr;
                when rf =>  sn <= ra;
                when ra =>  sn <= rl when ram_dv = '1' else ra;
                when rl =>  sn <= o when crff = PS_BURST_LEN-1 else rl;
                when o  =>  sn <= res when find = '1' else o;
                when others => sn <= s;
            end case;
        end process fsm;
        
        main: process(all)
        begin
            cw <= cwff;
            cr <= crff;
            rdbufn <= rdbuf;

            di <= diff;
            do <= doff;
            dm <= dmff;
            ad <= adff;
            
            ram_en   <= '0';
            ram_wr   <= '0';
            ram_addr <= (others => '0');
            ram_q    <= (others => '0');
            ram_mask <= (others => '0');

            fin <= '0';

            case s is
                when res => 
                    cw <= (others => '0');
                    cr <= (others => '0');
                    rdbufn <= (others => (others => '0'));

                    di <= (others => (others => '0'));
                    do <= (others => (others => '0'));
                    dm <= (others => (others => '0'));
                when idl => 
                    ad <= addr;
                    di <= din;
                    dm <= mask;
                when wr =>  
                    cw <= cwff + 1;
                    ram_en <= '1' when cwff = 0 else '0';
                    ram_wr <= '1' when cwff = 0 else '0';
                    ram_addr <= std_logic_vector(adff) when cwff = 0 else (others => '0');

                    ram_q <= diff(to_integer(cwff));
                    ram_mask <= dmff(to_integer(cwff));
                when rf =>  
                    ram_en <= '1';
                    ram_addr <= std_logic_vector(adff);
                    cw <= cwff + 1;
                when ra =>  
                    rdbufn(0) <= ram_d;
                when rl =>  
                    cw <= cwff + 1;
                    rdbufn(to_integer(cwff)) <= ram_d;
                    fin <= '1' when cwff = PS_BURST_LEN-1;
                when o  =>  
                when others =>
            end case;
        end process main;

    -- Combinatorial logic
    rst_n <= not rst;
    
    
end architecture rtl;