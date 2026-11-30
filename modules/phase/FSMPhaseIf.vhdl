----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	Finite State Machine as Phase Interface
----------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.core_pkg.all;
use work.register_pkg.all;
use work.instruction_pkg.all;

entity FSMPhaseIf is
    generic(
        CW : natural := 3;
        LEN_F : natural := 5;
        LEN_A : natural := 5;
        LEN_E : natural := 5
    );
    port (
        clk : in std_ulogic;
        rst : in std_ulogic;

        en : in  std_ulogic;
        p  : out phase_rec_t
        
    );
end entity FSMPhaseIf;

architecture rtl of FSMPhaseIf is
    signal cf,ca,ce : unsigned(3 downto 0);
    signal pc : phase_t;
begin
    seq: process(rst, clk)
    begin
        if rst = '1' then
            cf <= (others => '0');
            ca <= (others => '0');
            ce <= (others => '0');
            
            p <= (d, d, '0');
        elsif rising_edge(clk) then
            if en = '1' then
                
            else
                cf <= (others => '0');
                ca <= (others => '0');
                ce <= (others => '0');

                p <= (d, d, '0');
            end if;
        end if;
    end process seq;
end architecture rtl;