library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Score_Logic is
    Port (
        Board_Clock : in STD_LOGIC;
        Reset       : in STD_LOGIC;
        Food_Eaten  : in STD_LOGIC;
		  Win_Condition : out STD_LOGIC;
        Score       : out STD_LOGIC_VECTOR(10 downto 0)
    );
end Score_Logic;

architecture Behavioral of Score_Logic is
    signal Score_Reg : unsigned(10 downto 0) := (others => '0');
    signal Prev_Food_Eaten : STD_LOGIC := '0';
	 constant Win_Score : unsigned(10 downto 0) := to_unsigned(50, 11);
begin
    process(Board_Clock)
    begin
        if rising_edge(Board_Clock) then
            if Reset = '1' then
                Score_Reg <= (others => '0');
					 Win_Condition <= '0';
            else
                if Food_Eaten = '1' and Prev_Food_Eaten = '0' then
                    if Score_Reg < Win_Score then
                        Score_Reg <= Score_Reg + 1;
                    end if;
                end if;
					 if Score_Reg = Win_Score then
						  Win_Condition <= '1';
					 end if;
                Prev_Food_Eaten <= Food_Eaten;
            end if;
        end if;
	 end process;
	 Score <= std_logic_vector(Score_Reg);
end Behavioral;