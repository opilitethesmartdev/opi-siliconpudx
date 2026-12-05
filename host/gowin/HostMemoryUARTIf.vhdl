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
        AW : natural := 8;
        MSG_MAX : natural := 16
    );
    port (
        clk : in std_ulogic;
        rst : in std_ulogic;
        
        -- RX Application Interface
        msg_av  : out std_ulogic;
        msg_len : out unsigned(CW-1 downto 0);
        msg_ack : in std_ulogic;
        msg     : out uart_t(0 to BUFD-1);
        
        -- SRAM Interface
        clk  : out std_ulogic;
        en   : out std_ulogic;
        wren : out std_ulogic;
        addr : out unsigned(WORDDEPTH - 1 downto 0);
        din  : out std_ulogic_vector(WORDWIDTH - 1 downto 0);
        dout : in std_ulogic_vector(WORDWIDTH - 1 downto 0)
        
    );
end entity HostMemoryUARTIf;

architecture rtl of HostMemoryUARTIf is
    
begin
    
    
    
end architecture rtl;