LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

entity BCD_Converter IS -- convert a 6 bit binary to tens and ones
    port(
 binary : in  STD_LOGIC_VECTOR(5 DOWNTO 0);
 tens   : out STD_LOGIC_VECTOR(3 DOWNTO 0);
ones   : out STD_LOGIC_VECTOR(3 DOWNTO 0)
    );
end BCD_Converter;

architecture Behavioral OF BCD_Converter IS
begin

    process(binary)

variable value : integer; -- i used a variale here, because i needed a integer when doing the operations

   begin

 value := to_integer(unsigned(binary)); 

tens <= std_logic_vector(to_unsigned(value / 10, 4)); -- variable is plugged in here
ones <= std_logic_vector(to_unsigned(value MOD 10, 4));

end process;

END Behavioral;