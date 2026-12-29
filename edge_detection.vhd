LIBRARY ieee;
USE ieee.std_logic_1164.all;

ENTITY edge_detection IS
    Port ( 
        Clk_in       : in  STD_LOGIC;  
        button_in : in  STD_LOGIC;  -- active low
        counter : out STD_LOGIC   -- simple counter
    );
END edge_detection;

ARCHITECTURE Behavioral of edge_detection IS

signal current_state  : std_logic := '1'; -- active low, according to board
signal previous_state : std_logic := '1';

begin
process(Clk_in)
begin 

if rising_edge(Clk_in) -- this is the clock
then
	previous_state <= current_state;
      current_state  <= button_in;
		
		if (previous_state = '1' and current_state = '0') then -- this means there us an edge, so the detector begins
		--this is the main point of the edge detector.
           counter <= '1'; -- start a counter
      else
           counter <= '0'; -- nothing changed then
      end if;
end if;
    end process;

END Behavioral;
