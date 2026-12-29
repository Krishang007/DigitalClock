LIBRARY ieee;
USE ieee.std_logic_1164.all;

ENTITY alarm_notification_tb IS
End alarm_notification_tb;
Architecture Behaviour Of alarm_notification_tb Is
Component alarm_notification is

Port ( led :OUT STD_LOGIC_VECTOR (9 DOWNTO 0);
		trigger :in STD_LOGIC;
		Inclock : IN  STD_LOGIC
		);
		
END Component;

Signal clock_tb : STD_LOGIC := '0'; -- clock starts at 0

Signal trigger_tb : STD_LOGIC := '0'; -- the trigger must start unpressed

Signal led_tb : STD_LOGIC_VECTOR(9 downto 0); 

Begin


DUT: alarm_notification Port map (Inclock => clock_tb, trigger => trigger_tb, led => led_tb);



clkProcess: process
Begin

clock_tb <= '0';
wait for 10 ns;
clock_tb <= '1';
wait for 10 ns;
end process;


trigger_process: process
begin
    trigger_tb <= '0';
    wait for 20 ns;

    trigger_tb <= '1';
    wait for 200 ns;   --wasnt working with very little tests

    trigger_tb <= '0';
    wait for 100 ns;

    trigger_tb <= '1';
    wait for 200 ns;

    wait;
end process;
end behaviour;




