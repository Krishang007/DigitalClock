LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

ENTITY bcd_coverter_tb IS
End bcd_coverter_tb;

Architecture Behaviour Of bcd_coverter_tb Is

component BCD_Converter is
port(
 binary : in  STD_LOGIC_VECTOR(5 DOWNTO 0);
 tens   : out STD_LOGIC_VECTOR(3 DOWNTO 0);
ones   : out STD_LOGIC_VECTOR(3 DOWNTO 0)
    );
end component;


-- add testbench signals, but make sure to start bianry at zeros. this caused me many errors due to forgetting
Signal binary_tb : STD_LOGIC_VECTOR(5 DOWNTO 0) := (others => '0'); 
Signal tens_tb    : STD_LOGIC_VECTOR(3 DOWNTO 0);
Signal ones_tb    : STD_LOGIC_VECTOR(3 DOWNTO 0);

Begin

mapping: BCD_Converter Port map (binary => binary_tb, tens => tens_tb, ones => ones_tb);

proc: process
Begin
    binary_tb <= "000000";   --for the binary, value of 0 wiht bit length 6, 
    wait for 20 ns;

    binary_tb <= "001001";   -- expect tens=0 ones=9
    wait for 20 ns;

    binary_tb <= "001010";  -- expect tens=1 ones=0
    wait for 20 ns;

    binary_tb <= "101101";  -- expect tens=4 ones=5
    wait for 20 ns;

    binary_tb <= "111011";  -- expect tens=5 ones=9
    wait for 20 ns;

    binary_tb <= "111111";  -- expect tens=6 ones=3
    wait for 20 ns;

    wait;
End process;

end Behaviour;