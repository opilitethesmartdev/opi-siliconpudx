----------------------------------------------------------------------------
-- Project		:	OPI-siliconPUdx
-- Authors		:	opilitethesmartdev
-- Description	:	VHDL Reimplementations of saad's macro BFMs
----------------------------------------------------------------------------
-- SP 128x8
    library ieee;
    use ieee.std_logic_1164.all;
    use ieee.numeric_std.all;

    entity SP6TRBlock_128x8 is
        port (
            a   : in std_ulogic_vector(6 downto 0);
            d   : in std_ulogic_vector(7 downto 0);
            we  : in std_ulogic;
            clk : in std_ulogic;
            q  : out std_ulogic_vector(7 downto 0)        
        );
    end entity SP6TRBlock_128x8;

    architecture rtl of SP6TRBlock_128x8 is
        type mem_t is array(0 to 127) of std_ulogic_vector(7 downto 0);
        signal mem : mem_t;
        signal latch : std_ulogic_vector(6 downto 0);
    begin
        seq : process(clk)
        begin
            if rising_edge(clk) then
                latch <= a;
                q <= mem(to_integer(unsigned(a)));
                mem(to_integer(unsigned(latch))) <= d when we = '1';
            end if;
        end process;    
    end architecture rtl;

-- DP 128x8
    library ieee;
    use ieee.std_logic_1164.all;
    use ieee.numeric_std.all;

    entity DP8TRBlock_128x8 is
        port (
            a1   : in std_ulogic_vector(6 downto 0);
            a2   : in std_ulogic_vector(6 downto 0);
            d1   : in std_ulogic_vector(7 downto 0);
            d2   : in std_ulogic_vector(7 downto 0);
            we1  : in std_ulogic;
            we2  : in std_ulogic;
            clk1 : in std_ulogic;
            clk2 : in std_ulogic;
            q1  : out std_ulogic_vector(7 downto 0);
            q2  : out std_ulogic_vector(7 downto 0)  
        );
    end entity DP8TRBlock_128x8;

    architecture rtl of DP8TRBlock_128x8 is
        type mem_t is array(0 to 127) of std_ulogic_vector(7 downto 0);
        signal mem : mem_t;
        signal l1, l2 : std_ulogic_vector(6 downto 0);
    begin
        process(clk1)
        begin
            if rising_edge(clk1) then
                l1 <= a1;
                l2 <= a2;

                if we1 = '1' then
                    mem(to_integer(unsigned(l1))) <= d1;
                end if;

                if we2 = '1' then
                    mem(to_integer(unsigned(l2))) <= d2;
                end if;
            end if;
        end process;
        q1 <= mem(to_integer(unsigned(l1)));
        q2 <= mem(to_integer(unsigned(l2)));
    end architecture rtl;