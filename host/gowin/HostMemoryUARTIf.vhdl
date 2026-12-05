----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	Host-side Memory UART Interface
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.sm_pkg.all;
use work.core_pkg.all;
use work.uart_pkg.all;
use work.instruction_pkg.all;

entity HostMemoryUARTIf is
    generic(
        AW    : natural := 8;
        CW    : natural := 5;
        RBUFD : natural := 8;
        TBUFD : natural := 8
    );
    port (
        clk : in std_ulogic;
        rst : in std_ulogic;
        
        -- RX Application Interface
        msg_av  : in std_ulogic;
        msg_len : in unsigned(CW-1 downto 0);
        msg_ack : out std_ulogic;
        msg     : in uart_t(0 to RBUFD-1);

        -- TX Application Interface
        str_en   : out std_ulogic;
        str_len  : out unsigned(CW-1 - 1 downto 0);
        str_buf  : out uart_t(0 to TBUFD-1);
        str_ack  : out std_ulogic;
        str_done : in  std_ulogic;
        
        -- SRAM Interface
        ram_en   : out std_ulogic;
        ram_wren : out std_ulogic;
        ram_addr : out unsigned(AW - 1 downto 0);
        ram_din  : out std_ulogic_vector(WORDWIDTH - 1 downto 0);
        ram_dout : in std_ulogic_vector(WORDWIDTH - 1 downto 0)
        
    );
end entity HostMemoryUARTIf;

architecture rtl of HostMemoryUARTIf is    
    -- FSM Signals
        type s_t is (res, nop, lda, opf, opr, wb, w4f);
        signal s, sn : s_t;
    
    -- Internal signals
        signal cmdv : std_ulogic;
    -- Sequential Stored signals
        signal len, lenff  : unsigned(CW-1 downto 0);
        signal msgn, msgff : uart_t(0 to RBUFD-1);
        signal str, strff  : uart_t(0 to TBUFD-1);
begin
    -- FSM Processes
        ff: process(rst, clk)
        begin
            if rst = '1' then
                s <= res;
                
                lenff <= (others => '0');
                strff <= (others => (others => '0'));
                msgff <= (others => (others => '0'));
            elsif rising_edge(clk) then
                s <= sn;
                
                lenff <= len;
                strff <= str;
                msgff <= msgn;
            end if;
        end process ff;
        
        fsm: process(all)
        begin
            case s is
                when res => sn <= nop;
                when nop => sn <= lda when msg_av = '1' else nop;
                when lda => sn <= opf when cmdv = '1' else res;
                when opf => sn <= opr;
                when opr => sn <= wb;
                when wb  => sn <= w4f;
                when w4f => sn <= res when str_done = '1' else w4f;
                when others => sn <= s;
            end case;
        end process fsm;
        
        main: process(all)
            variable msg12merge : std_ulogic_vector(UWW*2-1 downto 0);
        begin
            msg12merge := msgff(1) & msgff(2);

            str <= strff;
            len <= lenff;
            msgn <= msgff;

            msg_ack <= '0';
            cmdv <= '0';
            
            ram_en <= '0';
            ram_wren <= '0';
            ram_addr <= (others => '0');
            ram_din <= (others => '0');
            
            str_en <= '0';
            str_ack <= '0';
            str_len <= (others => '0');
            str_buf <= (others => (others => '0'));

            case s is
                when res =>
                    len <= (others => '0');
                    msgn <= (others => (others => '0'));
                    str_ack <= '1';
                when nop =>
                when lda =>
                    msg_ack <= '1';
                    len <= msg_len;
                    msgn <= msg;

                    cmdv <= '1' when --msg_len >= 2 
                                (msg(0) = x"FA" and msg_len = 2) or
                                (msg(0) = x"FB" and msg_len = 3) or
                                (msg(0) = x"FC" and msg_len = 3) or
                                (msg(0) = x"FD" and msg_len = 6)
                                    -- or msg(0) = x"FE")
                                else '0';
                when opf =>
                    case lenff is
                        when to_unsigned(6, CW) =>
                            if msgff(0) = x"FD" then -- instruction write
                                ram_en <= '1';
                                ram_wren <= '1';
                                ram_addr <= unsigned(msg12merge(INSTD-1 downto 0));
                                ram_din <= msgff(3) & msgff(4) & msgff(5);
                            end if;
                        when to_unsigned(3, CW) =>
                            if msgff(0) = x"FC" then -- instruction read
                                ram_en <= '1';
                                ram_addr <= unsigned(msg12merge(INSTD-1 downto 0));
                            end if;
                        when others =>
                    end case;
                when opr =>
                    case lenff is
                        when to_unsigned(3, CW) =>
                            if msgff(0) = x"FC" then -- instruction read
                                str(0) <= ram_dout(UWW*3-1 downto UWW*2);
                                str(1) <= ram_dout(UWW*2-1 downto UWW*1);
                                str(2) <= ram_dout(UWW*1-1 downto 0);
                            end if;
                        when others =>
                    end case;
                when wb  =>
                    case lenff is
                        when to_unsigned(6, CW) =>
                            if msgff(0) = x"FD" then -- instruction write
                                str_en <= '1';
                                str_len <= to_unsigned(1, CW-1);
                                str_buf <= (others => (others => '1'));
                            end if;
                        when to_unsigned(3, CW) =>
                            if msgff(0) = x"FC" then -- instruction read
                                str_en <= '1';
                                str_len <= to_unsigned(3, CW-1);
                                str_buf <= strff;
                            end if;
                        when others =>
                    end case;
                when w4f =>
                when others =>
            end case;
        end process main;
end architecture rtl;