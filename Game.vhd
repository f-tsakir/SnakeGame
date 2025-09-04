library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Game is
    Port (
        Clock : in  STD_LOGIC;
        Reset_Button : in  STD_LOGIC;
		  Up_Button : in  STD_LOGIC;
		  Down_Button : in  STD_LOGIC;
		  Left_Button : in  STD_LOGIC;
		  Right_Button : in  STD_LOGIC;
        H_Sync : out STD_LOGIC;
        V_Sync : out STD_LOGIC;
		  SSEG_CA    : out std_logic_vector(7 downto 0);
		  SSEG_AN    : out std_logic_vector(3 downto 0);
        red : out STD_LOGIC_VECTOR(2 downto 0);
        green : out STD_LOGIC_VECTOR(2 downto 0);
        blue : out STD_LOGIC_VECTOR(1 downto 0)
    );
end Game;

architecture Structural of Game is
	 component Slow_Clock is
		port(
				Reset : in STD_LOGIC;
				Board_Clock : in STD_LOGIC;
				Slow_Clock : out STD_LOGIC
		);
	 end component;
	 
	 component Even_Slower_Clock is
		port(
				Reset : in  STD_LOGIC;
				Board_Clock : in  STD_LOGIC;
				Slowest_Clock : out  STD_LOGIC
		);
	 end component;
	 
	 component Sync_Gen is
		port(
				Board_Clock : in STD_LOGIC;
				Reset : in STD_LOGIC;
				H_Sync : out STD_LOGIC;
				V_Sync : out STD_LOGIC;
				X_Coord : out INTEGER range 0 to 799;
				Y_Coord : out INTEGER range 0 to 524
		);
	 end component;
	 
	 component Movement_Core is
		port(
				Board_Clock    : in  STD_LOGIC;
				Reset          : in  STD_LOGIC;
				Up_Button_In   : in  STD_LOGIC;
				Down_Button_In : in  STD_LOGIC;
				Left_Button_In : in  STD_LOGIC;
				Right_Button_In: in  STD_LOGIC;
				Speed_Mode      : in STD_LOGIC_VECTOR(2 downto 0);
				Snake_X        : out INTEGER range 0 to 799;
				Snake_Y        : out INTEGER range 0 to 524
		);
	 end component;
				
	 component Draw_Color is
		port(
				Enable : in STD_LOGIC;
				Reset : in STD_LOGIC;
				Board_Clock : in STD_LOGIC;
				X_Coord : in INTEGER range 0 to 799;
				Y_Coord : in INTEGER range 0 to 524;
				Snake_X : in INTEGER range 0 to 799;
				Snake_Y : in INTEGER range 0 to 524;
				Food_X : in INTEGER range 0 to 799;
				Food_Y : in INTEGER range 0 to 524;
				Win_Check : in STD_LOGIC;
				RGB_Out : out STD_LOGIC_VECTOR(7 downto 0)
		);
	 end component;
	 
	 component Food_Logic is
		port(
				Board_Clock : in  STD_LOGIC;
				Reset        : in  STD_LOGIC;
				Food_Eaten   : in  STD_LOGIC;
				Food_X       : out INTEGER range 0 to 799;
				Food_Y       : out INTEGER range 0 to 524
		);
	 end component;

	 component Collision_Logic is
		port(
				Board_Clock : in  STD_LOGIC;
				Reset     : in  STD_LOGIC;
				Snake_X   : in  INTEGER range 0 to 799;
				Snake_Y   : in  INTEGER range 0 to 524;
				Food_X    : in  INTEGER range 0 to 799;
				Food_Y    : in  INTEGER range 0 to 524;
				Food_Eaten : out STD_LOGIC
		);
	 end component;
	 
	 component Debouncer is
		port (
				Board_Clock : in STD_LOGIC;
				Button_In : in STD_LOGIC;
				Button_Out : out STD_LOGIC
		);
	 end component;
	 
	 component Score_Logic is
		port (
				Board_Clock : in STD_LOGIC;
				Reset : in STD_LOGIC;
				Food_Eaten : in STD_LOGIC;
				Win_Condition : out STD_LOGIC;
				Score : out STD_LOGIC_VECTOR(10 downto 0)
		);
	 end component;
	 
	 component BCD_Converter is
		port (
				binary : in STD_LOGIC_VECTOR(10 downto 0);
				thousands : out  STD_LOGIC_VECTOR(3 downto 0);
				hundreds : out  STD_LOGIC_VECTOR(3 downto 0);
				tens : out  STD_LOGIC_VECTOR(3 downto 0);
				ones : out  STD_LOGIC_VECTOR(3 downto 0)
		);
	 end component;
	 
	 component Seven_Segment_Display is
		port (
				BCD_In : in STD_LOGIC_VECTOR(3 downto 0);
				Segment_Out : out STD_LOGIC_VECTOR(7 downto 0)
		);
	 end component;
	 component nexys3_sseg_driver is
		port (
				 MY_CLK  : in  STD_LOGIC;
				 DIGIT0  : in  STD_LOGIC_VECTOR (7 downto 0);
				 DIGIT1  : in  STD_LOGIC_VECTOR (7 downto 0);
				 DIGIT2  : in  STD_LOGIC_VECTOR (7 downto 0);
				 DIGIT3  : in  STD_LOGIC_VECTOR (7 downto 0);
				 SSEG_CA_I : out STD_LOGIC_VECTOR (7 downto 0);
				 SSEG_AN_I : out STD_LOGIC_VECTOR (3 downto 0)
		);
	 end component;
    signal Pixel_Clock  : STD_LOGIC;
	 signal Game_Clock : STD_LOGIC;
	 signal Debounced_Reset : STD_LOGIC;
	 signal Debounced_Up : STD_LOGIC;
	 signal Debounced_Down : STD_LOGIC;
	 signal Debounced_Left : STD_LOGIC;
	 signal Debounced_Right : STD_LOGIC;
	 signal X_Coord_Temp : INTEGER range 0 to 799;
	 signal Y_Coord_Temp : INTEGER range 0 to 524;
	 signal Snake_X_Temp : INTEGER range 0 to 799;
	 signal Snake_Y_Temp : INTEGER range 0 to 524;
	 signal Food_X_Temp : INTEGER range 0 to 799;
	 signal Food_Y_Temp : INTEGER range 0 to 524;
	 signal Food_Respawn : STD_LOGIC;
	 signal Win_Internal : STD_LOGIC;
	 signal Score_Temp : STD_LOGIC_VECTOR(10 downto 0);
	 signal BCD_Out_Thousands : STD_LOGIC_VECTOR(3 downto 0);
	 signal BCD_Out_Hundreds : STD_LOGIC_VECTOR(3 downto 0);
	 signal BCD_Out_Tens : STD_LOGIC_VECTOR(3 downto 0);
	 signal BCD_Out_Ones : STD_LOGIC_VECTOR(3 downto 0);
	 signal Seven_Segment_Tens : STD_LOGIC_VECTOR(7 downto 0);
	 signal Seven_Segment_Ones : STD_LOGIC_VECTOR(7 downto 0);
	 signal Score_Out_Thousands : STD_LOGIC_VECTOR(7 downto 0);
	 signal Score_Out_Hundreds : STD_LOGIC_VECTOR(7 downto 0);
	 signal Score_Out_Tens : STD_LOGIC_VECTOR(7 downto 0);
	 signal Score_Out_Ones : STD_LOGIC_VECTOR(7 downto 0);
	 signal RGB_Internal : STD_LOGIC_VECTOR(7 downto 0);
	 signal Speed_Mode : STD_LOGIC_VECTOR(2 downto 0);
begin

    Slow_Clock_Unit : Slow_Clock
        port map (
            Reset => '0',
            Board_Clock => Clock,
            Slow_Clock => Pixel_Clock
        );
	 
	 Even_Slower_Clock_Unit : Even_Slower_Clock
		  port map (
				Reset => Debounced_Reset,
				Board_Clock => Clock,
				Slowest_Clock => Game_Clock
		  );

	 Reset_Button_Debouncer : Debouncer
		  port map (
				Board_Clock => Pixel_Clock,
				Button_In => Reset_Button,
				Button_Out => Debounced_Reset
		  );
	 Up_Button_Debouncer : Debouncer
		  port map (
				Board_Clock => Pixel_Clock,
				Button_In => Up_Button,
				Button_Out => Debounced_Up
		  );
		  
	 Down_Button_Debouncer : Debouncer
		  port map (
				Board_Clock => Pixel_Clock,
				Button_In => Down_Button,
				Button_Out => Debounced_Down
		  );

	 Left_Button_Debouncer : Debouncer
		  port map (
				Board_Clock => Pixel_Clock,
				Button_In => Left_Button,
				Button_Out => Debounced_Left
		  );

	 Right_Button_Debouncer : Debouncer
		  port map (
				Board_Clock => Pixel_Clock,
				Button_In => Right_Button,
				Button_Out => Debounced_Right
		  );	
    Sync_Gen_Unit : Sync_Gen
        port map (
            Board_Clock => Pixel_Clock,
            Reset => Debounced_Reset,
            H_Sync => H_Sync,
            V_Sync => V_Sync,
				X_Coord => X_Coord_Temp,
				Y_Coord => Y_Coord_Temp
        );
		  
	 Movement_Core_Unit : Movement_Core
		  port map(
				Board_Clock => Pixel_Clock,
				Reset => Debounced_Reset,
				Up_Button_In => Debounced_Up,
				Down_Button_In => Debounced_Down,
				Left_Button_In => Debounced_Left,
				Right_Button_In => Debounced_Right,
				Speed_Mode      => Speed_Mode,
				Snake_X => Snake_X_Temp,
				Snake_Y => Snake_Y_Temp
		  );
    Draw_Color_Unit : Draw_Color
        port map (
            Enable => '1',
            Reset => Debounced_Reset,
            Board_Clock => Pixel_Clock,
				X_Coord => X_Coord_Temp,
				Y_Coord => Y_Coord_Temp,
				Snake_X => Snake_X_Temp,
				Snake_Y => Snake_Y_Temp,
				Food_X => Food_X_Temp,
				Food_Y => Food_Y_Temp,
				Win_Check => Win_Internal,
            RGB_Out => RGB_Internal
        );
		  
	 Collision_Logic_Unit : Collision_Logic
		  port map(
				Board_Clock => Game_Clock,
				Reset => Debounced_Reset,
				Snake_X => Snake_X_Temp,
				Snake_Y => Snake_Y_Temp,
				Food_X => Food_X_Temp,
				Food_Y => Food_Y_Temp,
				Food_Eaten => Food_Respawn
		  );
		  
	 Food_Logic_Unit : Food_Logic
		  port map(
				Board_Clock => Pixel_Clock,
				Reset => Debounced_Reset, 
				Food_Eaten => Food_Respawn,
				Food_X => Food_X_Temp,
				Food_Y => Food_Y_Temp
		  );
	 
	 Score_Logic_Unit : Score_Logic
		  port map(
				Board_Clock => Pixel_Clock,
				Reset => Debounced_Reset,
				Food_Eaten => Food_Respawn,
				Win_Condition => Win_Internal,
				Score => Score_Temp
		  ); 
	
		 -- Set Speed_Mode based on score
	 Speed_Mode <=
		 "000" when unsigned(Score_Temp) < 5 else
		 "001" when unsigned(Score_Temp) < 10 else
		 "010" when unsigned(Score_Temp) < 15 else
		 "011" when unsigned(Score_Temp) < 20 else
		 "100";         -- ≥ 20 

	 BCD_Converter_Unit : BCD_Converter
		  port map(
				binary => Score_Temp,
				thousands => BCD_Out_Thousands,
				hundreds => BCD_Out_Hundreds,
				tens => BCD_Out_Tens,
				ones => BCD_Out_Ones
		  );
	 
	 Seven_Segment_Display_Thousands : Seven_Segment_Display
		  port map(
				BCD_In => BCD_Out_Thousands,
				Segment_Out => Score_Out_Thousands
		  );
	 Seven_Segment_Display_Hundreds : Seven_Segment_Display
		  port map(
				BCD_In => BCD_Out_Hundreds,
				Segment_Out => Score_Out_Hundreds
		  );
	 Seven_Segment_Display_Tens : Seven_Segment_Display
		  port map(
				BCD_In => BCD_Out_Tens,
				Segment_Out => Score_Out_Tens
		  );
	 Seven_Segment_Display_Ones : Seven_Segment_Display
		  port map(
				BCD_In => BCD_Out_Ones,
				Segment_Out => Score_Out_Ones
		  );
		  
	 nexys3_sseg_driver_Unit : nexys3_sseg_driver
		  port map(
				MY_CLK  => Pixel_Clock,
				DIGIT0  => Score_Out_Thousands,
				DIGIT1  => Score_Out_Hundreds,
				DIGIT2  => Score_Out_Tens,
				DIGIT3  => Score_Out_Ones,
				SSEG_CA_I => SSEG_CA,
				SSEG_AN_I => SSEG_AN
		  );
		  
	 red <= RGB_Internal(7 downto 5);
	 green <= RGB_Internal(4 downto 2);
	 blue <= RGB_Internal(1 downto 0);

end Structural; 