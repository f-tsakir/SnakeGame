library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity BCD_Converter is
    Port ( 
        binary    : in  STD_LOGIC_VECTOR(10 downto 0);  -- 11-bit input (0-2047)
        thousands : out STD_LOGIC_VECTOR(3 downto 0);   -- BCD thousands digit
        hundreds  : out STD_LOGIC_VECTOR(3 downto 0);   -- BCD hundreds digit
        tens      : out STD_LOGIC_VECTOR(3 downto 0);   -- BCD tens digit
        ones      : out STD_LOGIC_VECTOR(3 downto 0)    -- BCD ones digit
    );
end BCD_Converter;
architecture Behavioral of BCD_Converter is
begin
    conversion_process: process(binary)
        variable binary_shift : std_logic_vector(10 downto 0);
        variable bcd_accum    : std_logic_vector(15 downto 0); -- 4 digits x 4 bits
    begin
        -- Initialize registers
        binary_shift := binary;
        bcd_accum    := (others => '0');

        -- Process each bit from MSB to LSB
        for bit_position in 0 to 10 loop
            -- Shift stage (left shift both registers)
            bcd_accum    := bcd_accum(14 downto 0) & binary_shift(10);
            binary_shift := binary_shift(9 downto 0) & '0';

            -- BCD digit adjustment (skip on final iteration)
            if bit_position < 10 then
                -- Check and adjust each BCD digit if > 4
                for digit in 0 to 3 loop
                    case digit is
                        when 0 =>   -- Ones place
                            if unsigned(bcd_accum(3 downto 0)) > 4 then
                                bcd_accum(3 downto 0) := std_logic_vector(unsigned(bcd_accum(3 downto 0)) + 3);
                            end if;
                        when 1 =>   -- Tens place
                            if unsigned(bcd_accum(7 downto 4)) > 4 then
                                bcd_accum(7 downto 4) := std_logic_vector(unsigned(bcd_accum(7 downto 4)) + 3);
                            end if;
                        when 2 =>   -- Hundreds place
                            if unsigned(bcd_accum(11 downto 8)) > 4 then
                                bcd_accum(11 downto 8) := std_logic_vector(unsigned(bcd_accum(11 downto 8)) + 3);
                            end if;
                        when 3 =>   -- Thousands place
                            if unsigned(bcd_accum(15 downto 12)) > 4 then
                                bcd_accum(15 downto 12) := 
std_logic_vector(unsigned(bcd_accum(15 downto 12)) + 3);
                            end if;
                    end case;
                end loop;
            end if;
        end loop;

        -- Assign final BCD values to outputs
        thousands <= bcd_accum(15 downto 12);
        hundreds  <= bcd_accum(11 downto 8);
        tens      <= bcd_accum(7 downto 4);
        ones      <= bcd_accum(3 downto 0);
    end process conversion_process;
end Behavioral;
