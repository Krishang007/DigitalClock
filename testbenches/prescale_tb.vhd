LIBRARY ieee;
USE ieee.std_logic_1164.all;

ENTITY prescale_tb IS
End prescale_tb;
Architecture Behaviour Of prescale_tb Is
Component PreScale is

Generic (Data_Width : Integer := 25);

Port( Clkin : In STD_LOGIC;
		Clkout : Out STD_LOGIC);

		
END Component;

Signal clock_tb : STD_LOGIC := '0'; -- clock starts at 0, and after rigourous testing
Signal clockout_tb : STD_LOGIC ; -- clock starts at 0


Begin
DUT: PreScale 
Generic map (Data_Width => 3) -- for some odd reason, when i keep it at 25 for the width, the wave shows UUUUUUUU forveer. 
--after some searching up i changed it down and it works
Port map (Clkin => clock_tb, Clkout => clockout_tb); -- map it very simply


clkProcess: process
Begin

clock_tb <= '0';
wait for 10 ns;
clock_tb <= '1';
wait for 10 ns;
end process;



end behaviour;




