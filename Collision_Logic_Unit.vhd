library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Collision_Logic is
    Port (
        Board_Clock     : in  STD_LOGIC;
        Reset     : in  STD_LOGIC;
        Snake_X   : in  INTEGER range 0 to 799;
        Snake_Y   : in  INTEGER range 0 to 524;
        Food_X    : in  INTEGER range 0 to 799;
        Food_Y    : in  INTEGER range 0 to 524;
        Food_Eaten : out STD_LOGIC
    );
end Collision_Logic;

architecture Behavioral of Collision_Logic is
begin
    process(Board_Clock)
    begin
        if rising_edge(Board_Clock) then
            if Reset = '1' then
                Food_Eaten <= '0';
            elsif (Snake_X < Food_X + 10) and (Snake_X + 30 > Food_X) and
                  (Snake_Y < Food_Y + 10) and (Snake_Y + 30 > Food_Y) then
                Food_Eaten <= '1';
            else
                Food_Eaten <= '0';
            end if;
        end if;
    end process;
end Behavioral;