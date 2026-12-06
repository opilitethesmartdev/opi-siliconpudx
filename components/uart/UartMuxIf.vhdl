----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	UART Mux Interface
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.uart_pkg.all;
use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity UartMuxIf is
    port (
        sel : in std_ulogic;
        
        rx : in std_ulogic;
        tx : out std_ulogic;
        
        rx_0 : out std_ulogic;
        tx_0 : in std_ulogic;
        
        rx_1 : out std_ulogic;
        tx_1 : in std_ulogic
    );
end entity UartMuxIf;

architecture rtl of UartMuxIf is
begin
    tx <= tx_1 when sel = '1' else tx_0;
    rx_0 <= rx when sel = '0' else '1';
    rx_1 <= rx when sel = '1' else '1';
end architecture rtl;