----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	Execution Unit
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity ExecutionUnit is
    port (
        clk : in std_ulogic;
        rst : in std_ulogic;
        en  : in std_ulogic;
        
        -- PCIf
        pc_cmd : out std_ulogic_vector(1 downto 0);
        pc_ovr : out unsigned(INSTD - 1 downto 0);

        -- RegisterBank mirrored access
        reg_cmd  : out std_ulogic_vector(1 downto 0); --[read][write]; xor = en
        reg_addr : out unsigned(WORDWIDTH - 1 downto 0); 
        reg_din  : out std_ulogic_vector(WORDWIDTH - 1 downto 0);
        reg_dout : in  std_ulogic_vector(WORDWIDTH - 1 downto 0);

        -- Current instruction
        ins_i : in inst_rec_t
    );
end entity ExecutionUnit;

architecture rtl of ExecutionUnit is
    signal phase : unsigned(3 downto 0);
    signal temp, tempff  : std_ulogic_vector(WORDWIDTH - 1 downto 0);

    -- Decode the command one cycle before execution phase 0. The execution
    -- phase counter is at 15 during the first enabled cycle, so this register
    -- is ready before any command-dependent output is used.
    signal cmd_dec : std_ulogic_vector(10 downto 0);

begin
    cmd_decode : process(clk, rst)
    begin
        if rst = '1' then
            cmd_dec <= "00000000001"; -- ndf
        elsif rising_edge(clk) then
            case ins_i.cmd is
                when ndf => cmd_dec <= "00000000001";
                when nop => cmd_dec <= "00000000010";
                when inc => cmd_dec <= "00000000100";
                when dec => cmd_dec <= "00000001000";
                when isz => cmd_dec <= "00000010000";
                when jmp => cmd_dec <= "00000100000";
                when stp => cmd_dec <= "00001000000";
                when wrr => cmd_dec <= "00010000000";
                when bop => cmd_dec <= "00100000000";
                when izb => cmd_dec <= "01000000000";
                when mss => cmd_dec <= "10000000000";
            end case;
        end if;
    end process cmd_decode;

    phaseff: process(clk)
    begin
        if rst = '1' then
            phase <= (others => '0');
            tempff <= (others => '0');
        elsif rising_edge(clk) then
            if en = '1' then
                phase <= phase + 1;
                tempff <= temp;
            else
                phase <= (others => '1');
                tempff <= (others => '0');
            end if;
        end if;
    end process phaseff;

    main: process(all)
        variable merged   : std_ulogic_vector(PARAMW * 2 - 1 downto 0);
        variable local    : std_ulogic_vector(WORDWIDTH - 1 downto 0);
        variable localbit : std_ulogic;
        variable index    : integer;
    begin
        merged := ins_i.param0 & ins_i.param1;
        local := (others => '0');
        localbit := '0';
        index := 0;
        
        pc_cmd <= "00";
        pc_ovr <= (others => '0');

        reg_cmd  <= "00";
        reg_addr <= (others => '0');
        reg_din  <= (others => '0');
        
        temp <= tempff;

        if en = '1' then
            case cmd_dec is
                when "00000000001" => -- ndf
                when "00001000000" => -- stp
                when "00000100000" => -- jmp    
                    case phase is
                        when x"0" =>
                            pc_cmd <= "11";
                            pc_ovr <= resize(unsigned(merged), INSTD);
                        when others =>
                    end case;
                when "00000010000" => -- isz    
                    case phase is
                        when x"0" =>
                            reg_cmd  <= "10";
                            reg_addr <= unsigned(ins_i.param0(WORDWIDTH - 1 downto 0));
                        when x"1" =>
                            pc_cmd <= "01" when reg_dout = ins_i.param1 else "10";
                        when others =>
                    end case;
                when "00000001000" => -- dec    
                    case phase is
                        when x"0" =>
                            pc_cmd <= "10";

                            reg_cmd  <= "10";
                            reg_addr <= unsigned(ins_i.param0(WORDWIDTH - 1 downto 0));
                        when x"1" =>
                            reg_cmd  <= "01";
                            reg_addr <= unsigned(ins_i.param0(WORDWIDTH - 1 downto 0));
                            reg_din <= std_ulogic_vector(unsigned(reg_dout) - unsigned(ins_i.param1));
                        when others =>
                    end case;
                when "00000000100" => -- inc    
                    case phase is
                        when x"0" =>
                            pc_cmd <= "10";

                            reg_cmd  <= "10";
                            reg_addr <= unsigned(ins_i.param0(WORDWIDTH - 1 downto 0));
                        when x"1" =>
                            reg_cmd  <= "01";
                            reg_addr <= unsigned(ins_i.param0(WORDWIDTH - 1 downto 0));
                            reg_din  <= std_ulogic_vector(unsigned(reg_dout) + unsigned(ins_i.param1));
                        when others =>
                    end case;
                when "00010000000" => -- wrr
                    case phase is
                        when x"0" => pc_cmd <= "10";
                            reg_addr <= unsigned(ins_i.param0);
                        when x"1" =>
                            reg_cmd  <= "01";
                            reg_addr <= unsigned(ins_i.param0);
                            reg_din  <= ins_i.param1;
                        when others =>
                    end case;
                when "00100000000" => -- bop
                    case phase is
                        when x"0" => pc_cmd <= "10";
                            reg_cmd  <= "10";
                            reg_addr <= unsigned(ins_i.param0);
                        when x"1" =>
                            reg_cmd  <= "01";
                            reg_addr <= unsigned(ins_i.param0);

                            temp <= reg_dout;
                            reg_din <= reg_dout;

                            index := to_integer(unsigned(ins_i.param1(2 downto 0)));

                            case ins_i.param1(WORDWIDTH-1 downto WORDWIDTH-3) is
                                when "000" =>
                                    reg_din(index) <= '0';
                                when "010" =>
                                    reg_din(index) <= '0';

                                when "001" =>
                                    reg_din(index) <= '1';
                                when "011" =>
                                    reg_din(index) <= '1';

                                when "100" =>
                                    reg_din(index) <= not reg_dout(index);
                                when "110" =>
                                    reg_din(index) <= not reg_dout(index);
                                when others =>
                            end case;
                        when x"2" => temp <= (others => '0');
                            reg_cmd  <= "01";
                            reg_addr <= unsigned(ins_i.param0);

                            reg_din <= tempff;

                            index := to_integer(unsigned(ins_i.param1(2 downto 0)));

                            case ins_i.param1(WORDWIDTH-1 downto WORDWIDTH-3) is
                                when "010" =>
                                    reg_din(index) <= '1';

                                when "011" =>
                                    reg_din(index) <= '0';

                                when "110" =>
                                    reg_din(index) <= tempff(index);
                                when others =>
                            end case;
                        when others =>
                    end case;                
                when "01000000000" => -- izb    
                    case phase is
                        when x"0" =>
                            reg_cmd  <= "10";
                            reg_addr <= unsigned(ins_i.param0(WORDWIDTH - 1 downto 0));
                        when x"1" =>
                            localbit := reg_dout(to_integer(unsigned(ins_i.param1(2 downto 0))));
                            pc_cmd <= "01" when localbit = '0' else "10";
                        when others =>
                    end case;
                when "10000000000" => -- mss
                when others =>
                    case phase is
                        when x"0" => pc_cmd <= "10";
                        when x"3" => temp <= (others => '0');
                        when others =>
                    end case;
            end case;
        end if;
    end process main;
end rtl; -- rtl