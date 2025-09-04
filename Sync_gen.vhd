library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity Sync_Gen is
    Port (
        Board_Clock : in  STD_LOGIC;  -- 25 MHz pixel clock
        Reset : in  STD_LOGIC;
        H_Sync : out STD_LOGIC;
        V_Sync : out STD_LOGIC;
		  X_Coord : out INTEGER range 0 to 799;
		  Y_Coord : out INTEGER range 0 to 524
    );
end Sync_Gen;
architecture Behavioral of Sync_Gen is
    constant H_DISPLAY : integer := 640;
    constant H_FRONT   : integer := 16;
    constant Ho_SYNC    : integer := 96;
    constant H_BACK    : integer := 48;
    constant H_TOTAL   : integer := H_DISPLAY + H_FRONT + Ho_SYNC + H_BACK;
    constant V_DISPLAY : integer := 480;
    constant V_FRONT   : integer := 10;
    constant Ve_SYNC    : integer := 2;
    constant V_BACK    : integer := 33;
    constant V_TOTAL   : integer := V_DISPLAY + V_FRONT + Ve_SYNC + V_BACK;

    signal h_count : integer range 0 to H_TOTAL-1 := 0;
    signal v_count : integer range 0 to V_TOTAL-1 := 0;
begin
    process(Board_Clock)
    begin
        if rising_edge(Board_Clock) then
            if Reset = '1' then
                h_count <= 0;
                v_count <= 0;
            else
                if h_count = H_TOTAL - 1 then
                    h_count <= 0;
                    if v_count = V_TOTAL - 1 then
                        v_count <= 0;
                    else
                        v_count <= v_count + 1;
                    end if;
                else
                    h_count <= h_count + 1;
                end if;
            end if;
        end if;
    end process;

    H_Sync <= '0' when (h_count >= H_DISPLAY + H_FRONT and h_count < H_DISPLAY + H_FRONT + Ho_SYNC) else '1';
    V_Sync <= '0' when (v_count >= V_DISPLAY + V_FRONT and v_count < V_DISPLAY + V_FRONT + Ve_SYNC) else '1';
	 
	 X_Coord <= h_count;
	 Y_Coord <= v_count;
end Behavioral;