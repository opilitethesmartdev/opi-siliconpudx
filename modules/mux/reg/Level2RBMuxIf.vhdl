----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	Register Access Dual Mux
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity Level2RBMuxIf is
    port (
        sel_x : in std_ulogic;
        sel_y : in std_ulogic;
        
        -- Source Interface
        reg_cmd  : out std_ulogic_vector(1 downto 0);
        reg_addr : out unsigned(WORDWIDTH-1 downto 0);
        reg_i : out std_ulogic_vector(WORDWIDTH-1 downto 0);
        reg_o : in  std_ulogic_vector(WORDWIDTH-1 downto 0);
        
        -- Interface X
        reg_x_cmd  : in std_ulogic_vector(1 downto 0);
        reg_x_addr : in unsigned(WORDWIDTH-1 downto 0);
        reg_x_i : in  std_ulogic_vector(WORDWIDTH-1 downto 0);
        reg_x_o : out std_ulogic_vector(WORDWIDTH-1 downto 0);

        -- Interface Y0
        reg_y0_cmd  : in std_ulogic_vector(1 downto 0);
        reg_y0_addr : in unsigned(WORDWIDTH-1 downto 0);
        reg_y0_i : in  std_ulogic_vector(WORDWIDTH-1 downto 0);
        reg_y0_o : out std_ulogic_vector(WORDWIDTH-1 downto 0);
        
        -- Interface Y1
        reg_y1_cmd  : in std_ulogic_vector(1 downto 0);
        reg_y1_addr : in unsigned(WORDWIDTH-1 downto 0);
        reg_y1_i : in  std_ulogic_vector(WORDWIDTH-1 downto 0);
        reg_y1_o : out std_ulogic_vector(WORDWIDTH-1 downto 0)
    );
end entity Level2RBMuxIf;

architecture rtl of Level2RBMuxIf is
begin
    mux : process(
        sel_x, sel_y,
        reg_x_cmd,  reg_y0_cmd,  reg_y1_cmd, 
        reg_x_addr, reg_y0_addr, reg_y1_addr,
        reg_x_i,    reg_y0_i,    reg_y1_i,
        reg_o 
    ) begin
        reg_cmd  <= (others => '0');
        reg_addr <= (others => '0');
        reg_i    <= (others => '0');

        reg_x_o   <= (others => '0');
        reg_y1_o  <= (others => '0');
        reg_y0_o  <= (others => '0');

        if sel_x = '1' then
            reg_cmd  <= reg_x_cmd;
            reg_addr <= reg_x_addr;
            reg_i    <= reg_x_i;
            reg_x_o  <= reg_o;
        else
            if sel_y = '1' then
                reg_cmd  <= reg_y1_cmd;
                reg_addr <= reg_y1_addr;
                reg_i    <= reg_y1_i;
                reg_y1_o  <= reg_o;
            else
                reg_cmd  <= reg_y0_cmd;
                reg_addr <= reg_y0_addr;
                reg_i    <= reg_y0_i;
                reg_y0_o  <= reg_o;
            end if;
        end if;
    end process mux;
end rtl;
