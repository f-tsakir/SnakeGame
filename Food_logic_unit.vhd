library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Food_Logic is
    Port (
        Board_Clock        : in  STD_LOGIC;  -- 100 MHz or slower game clock
        Reset        : in  STD_LOGIC;
        Food_Eaten   : in  STD_LOGIC;
        Food_X       : out INTEGER range 0 to 799;
        Food_Y       : out INTEGER range 0 to 524
    );
end Food_Logic;

architecture Behavioral of Food_Logic is
    signal Food_X_Temp : INTEGER range 0 to 799 := 100;
    signal Food_Y_Temp : INTEGER range 0 to 524 := 100;
    signal Rand_Seed   : unsigned(15 downto 0) := x"ACE1";
    signal Rand_Clock  : integer range 0 to 2 := 0;
begin
    process(Board_Clock)
    begin
        if rising_edge(Board_Clock) then
            -- Constantly update LFSR
            Rand_Seed <= Rand_Seed(14 downto 0) &
                        (Rand_Seed(15) xor Rand_Seed(13) xor Rand_Seed(12) xor Rand_Seed(10));

            if Reset = '1' then
                Food_X_Temp <= 100;
                Food_Y_Temp <= 100;
                Rand_Seed <= x"ACE1";

            elsif Food_Eaten = '1' then
                -- Ensure it doesn't repeat the same value with more randomness
                Rand_Clock <= (Rand_Clock + 1) mod 3;

                -- Use more of the seed bits for better spread
                Food_X_Temp <= 10 + (to_integer(Rand_Seed(11 downto 4)) mod 61) * 10;  -- 10-630
                Food_Y_Temp <= 10 + (to_integer(Rand_Seed(7 downto 0)) mod 46) * 10;   -- 10-470
            end if;
        end if;
    end process;

    Food_X <= Food_X_Temp;
    Food_Y <= Food_Y_Temp;

end Behavioral;