library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Movement_Core is
    Port (
        Board_Clock     : in STD_LOGIC;
        Reset           : in STD_LOGIC;
        Up_Button_In    : in STD_LOGIC;
        Down_Button_In  : in STD_LOGIC;
        Left_Button_In  : in STD_LOGIC;
        Right_Button_In : in STD_LOGIC;
		  Speed_Mode      : in STD_LOGIC_VECTOR(2 downto 0);
        Snake_X         : out INTEGER range 0 to 799;
        Snake_Y         : out INTEGER range 0 to 524
    );
end Movement_Core;

architecture Behavioral of Movement_Core is
    signal Snake_X_Temp : INTEGER := 305;
    signal Snake_Y_Temp : INTEGER := 225;
    type Direction is (HALT, UP, DOWN, LEFT, RIGHT);
    signal Direction_Now : Direction := HALT;

    signal MAX_COUNT : INTEGER := 100_000;  -- ~0.1s at 100 MHz
    signal Move_Counter : INTEGER range 0 to 1_000_000 := 0;

    constant SNAKE_SIZE  : INTEGER := 30;
    constant BORDER_SIZE : INTEGER := 10;
    constant MAX_X : INTEGER := 639 - BORDER_SIZE - SNAKE_SIZE; -- 599
    constant MAX_Y : INTEGER := 479 - BORDER_SIZE - SNAKE_SIZE; -- 439
begin
    process(Board_Clock)
    begin
        if rising_edge(Board_Clock) then
			   
				if Speed_Mode = "000" then
                Max_Count <= 150_000; -- slowest
            elsif Speed_Mode = "001" then
                Max_Count <= 120_000;
            elsif Speed_Mode = "010" then
                Max_Count <= 80_000;
            elsif Speed_Mode = "011" then
                Max_Count <= 60_000;
            else
                Max_Count <= 40_000; -- fastest
            end if;
				
            if Reset = '1' then
                Snake_X_Temp <= 305;
                Snake_Y_Temp <= 225;
                Direction_Now <= HALT;
                Move_Counter <= 0;

            -- Direction latch
            elsif Up_Button_In = '1' then
                Direction_Now <= UP;
            elsif Down_Button_In = '1' then
                Direction_Now <= DOWN;
            elsif Left_Button_In = '1' then
                Direction_Now <= LEFT;
            elsif Right_Button_In = '1' then
                Direction_Now <= RIGHT;

            -- Movement on tick
            elsif Move_Counter = MAX_COUNT then
                Move_Counter <= 0;

                case Direction_Now is
                    when HALT => null;
                    when UP =>
                        if Snake_Y_Temp > BORDER_SIZE then
                            Snake_Y_Temp <= Snake_Y_Temp - 1;
                        end if;
                    when DOWN =>
                        if Snake_Y_Temp < MAX_Y then
                            Snake_Y_Temp <= Snake_Y_Temp + 1;
                        end if;
                    when LEFT =>
                        if Snake_X_Temp > BORDER_SIZE then
                            Snake_X_Temp <= Snake_X_Temp - 1;
                        end if;
                    when RIGHT =>
                        if Snake_X_Temp < MAX_X then
                            Snake_X_Temp <= Snake_X_Temp + 1;
                        end if;
                end case;
            else
                Move_Counter <= Move_Counter + 1;
            end if;
        end if;
    end process;

    Snake_X <= Snake_X_Temp;
    Snake_Y <= Snake_Y_Temp;
end Behavioral;