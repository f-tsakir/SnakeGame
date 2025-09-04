library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;


entity Draw_Color is
	port (
			Enable : in  STD_LOGIC;
			Reset  : in  STD_LOGIC;
			Board_Clock : in  STD_LOGIC;
			X_Coord : in INTEGER range 0 to 799;
			Y_Coord : in INTEGER range 0 to 524;
			Snake_X : in INTEGER range 0 to 799;
			Snake_Y : in INTEGER range 0 to 524;
			Food_X : in INTEGER range 0 to 799;
			Food_Y : in INTEGER range 0 to 524;
			Win_Check : in STD_LOGIC;
			RGB_Out : out STD_LOGIC_VECTOR(7 downto 0)
	);
end Draw_Color;

architecture Behavioral of Draw_Color is
signal RGB_Temp : STD_LOGIC_VECTOR (7 downto 0) := (others => '0');

begin
    process(Board_Clock)
    begin
        if rising_edge(Board_Clock) then
            if Reset = '1' then
                RGB_Temp <= (others => '0');
            elsif Enable = '1' then
					 if Win_Check = '1' then
						  RGB_Temp <= "11100011";
                elsif X_Coord < 640 and Y_Coord < 480 then
                    -- Green border
                    if (X_Coord < 10) or (X_Coord > 629) or (Y_Coord < 10) or (Y_Coord > 469) then
                        RGB_Temp <= "00011100";  -- Green

                    -- Snake
                    elsif (X_Coord >= Snake_X and X_Coord < Snake_X + 30) and
                          (Y_Coord >= Snake_Y and Y_Coord < Snake_Y + 30) then
                        RGB_Temp <= "11111111";  -- White

                    -- Food
                    elsif (X_Coord >= Food_X and X_Coord < Food_X + 10) and
                          (Y_Coord >= Food_Y and Y_Coord < Food_Y + 10) then
                        RGB_Temp <= "11100000";  -- Red
                    -- Background
                    elsif ((X_Coord / 20) mod 2 = (Y_Coord / 20) mod 2) then
                        RGB_Temp <= "00100100";  -- Dim green

                    -- Default
                    else
                        RGB_Temp <= (others => '0');
                    end if;
                else
                    RGB_Temp <= (others => '0');
                end if;
            end if;
        end if;
	end process;
	
	RGB_Out <= RGB_Temp;
end Behavioral;