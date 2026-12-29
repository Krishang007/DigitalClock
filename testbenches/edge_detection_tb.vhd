LIBRARY ieee;
USE ieee.std_logic_1164.all;

ENTITY edge_detection_tb IS
End edge_detection_tb;
Architecture Behaviour Of edge_detection_tb Is
Component edge_detection is

Port ( 
 Clk_in       : in  STD_LOGIC;  
  button_in : in  STD_LOGIC;  -- active low
 counter : out STD_LOGIC   -- simple counter
    );
	 
	END Component;
	
Signal clock_tb2 : STD_LOGIC := '0'; -- clock starts at 0

Signal button_in_tb : STD_LOGIC := '1'; -- the trigger must start unpressed

Signal counter_tb : STD_LOGIC;

Begin


testing: edge_detection Port map (Clk_in => clock_tb2, button_in => button_in_tb, counter => counter_tb);


clock_test : process 

Begin
clock_tb2 <= '0'; -- same as before, force values back and forth
wait for 10 ns;

clock_tb2 <= '1';

wait for 10 ns;
clock_tb2 <= '0';
wait for 10 ns;

clock_tb2 <= '1';

wait for 10 ns;

End process;

button_test : process

Begin

button_in_tb <= '0'; -- force the button_in to be 0 or 1
wait for 5 ns; -- this allows us to check if the counter is working

button_in_tb <= '1';

wait for 15 ns;
	

button_in_tb <= '0';
wait for 25 ns;

button_in_tb <= '1';
wait for 10 ns;

wait;

End process;


end behaviour;



