library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Debouncer is
    Port ( 
        Board_Clock : in  STD_LOGIC;
        Button_In    : in  STD_LOGIC;
        Button_Out   : out STD_LOGIC
    );
end Debouncer;
architecture Behavioral of Debouncer is
    signal shift_reg_lnl : std_logic_vector(3 downto 0) := "0000";
    signal db_btnl       : std_logic := '0';
    signal prev_db_btnl  : std_logic := '0';
    signal Button_Out_Internal     : std_logic := '0';

begin

    process(Board_Clock)
    begin
        if rising_edge(Board_Clock) then
            shift_reg_lnl <= shift_reg_lnl(2 downto 0) & Button_In;
            prev_db_btnl  <= db_btnl;
            if shift_reg_lnl = "1111" then
                db_btnl <= '1';
            else
                db_btnl <= '0';
            end if;
            if (prev_db_btnl = '1') and (db_btnl = '0') then
                Button_Out_Internal <= '1';
            else
                Button_Out_Internal <= '0';
            end if;
        end if;
    end process;

    Button_Out  <= Button_Out_Internal;

end Behavioral;