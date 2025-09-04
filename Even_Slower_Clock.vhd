library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Even_Slower_Clock is
    Port (
        Reset        : in  STD_LOGIC;
        Board_Clock  : in  STD_LOGIC;  
        Slowest_Clock   : out STD_LOGIC  
    );
end Even_Slower_Clock;
architecture Behavioral of Even_Slower_Clock is
    constant MAX_COUNT : integer := 1_000_000; 
    signal Clock_Counter : integer range 0 to MAX_COUNT := 0;
    signal Clock_Internal : STD_LOGIC := '0';
begin
    process(Board_Clock)
    begin
        if rising_edge(Board_Clock) then
            if Reset = '1' then
                Clock_Counter   <= 0;
                Clock_Internal <= '0';
            elsif Clock_Counter = MAX_COUNT then
                Clock_Counter   <= 0;
                Clock_Internal <= not Clock_Internal;
            else
                Clock_Counter <= Clock_Counter + 1;
            end if;
        end if;
    end process;
    Slowest_Clock <= Clock_Internal;
end Behavioral;