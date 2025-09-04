library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library UNISIM;
use UNISIM.VComponents.all;

entity Seven_Segment_Display is
    Port ( BCD_In : in  STD_LOGIC_VECTOR (3 downto 0);
           Segment_Out : out  STD_LOGIC_VECTOR (7 downto 0));
end Seven_Segment_Display;

architecture Dataflow of Seven_Segment_Display is

begin
	with BCD_In select
		Segment_Out <="11000000" when "0000",
		"11111001" when "0001",
		"10100100" when "0010",
		"10110000" when "0011",
		"10011001" when "0100",
		"10010010" when "0101",
		"10000010" when "0110",
		"11111000" when "0111",
		"10000000" when "1000",
		"10010000" when "1001",
		"11111111" when others;
end Dataflow;