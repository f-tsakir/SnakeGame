library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Slow_Clock is
    Port (
        Reset : in  STD_LOGIC;  
        Board_Clock : in  STD_LOGIC;  
        Slow_Clock : out STD_LOGIC  
    );
end Slow_Clock;
architecture Behavioral of Slow_Clock is
    signal Clock_Count   : integer range 0 to 1 := 0;
    signal Internal_Clock : STD_LOGIC := '0';
begin

    process(Board_Clock)
    begin
        if rising_edge(Board_Clock) then
            if Reset = '1' then
                Clock_Count <= 0;
                Internal_Clock <= '0';
            elsif Clock_Count = 1 then
                Clock_Count <= 0;
                Internal_Clock <= not Internal_Clock;
            else
                Clock_Count <= Clock_Count + 1;
            end if;
        end if;
    end process;

    Slow_Clock <= Internal_Clock;
end Behavioral;