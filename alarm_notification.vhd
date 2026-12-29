LIBRARY ieee;
USE ieee.std_logic_1164.all;

ENTITY alarm_notification IS
Port ( led :OUT STD_LOGIC_VECTOR (9 DOWNTO 0);
		trigger :in STD_LOGIC;
		Inclock : IN  STD_LOGIC
		);
		
END alarm_notification;

ARCHITECTURE Behavioral of alarm_notification IS

COMPONENT PreScale -- we use pre scale as we dont need a fast clock for this, since this is a alarm
        Generic (Data_Width : Integer := 25); -- based on size of prescale
        Port( 
            Clkin  : In STD_LOGIC;
            Clkout : Out STD_LOGIC
        );
    END COMPONENT;

    signal slowclock   : std_logic; -- just a wire 
    signal Enable : std_logic := '0'; --this is the enable, if the alram is on, enabke is 1, etc

BEGIN

Prescaler : Prescale -- instantiate
Generic map(Data_Width => 25)
Port map( Clkin => Inclock, Clkout => slowclock); -- map the ports



process(Inclock)
begin 

if rising_edge(Inclock)
then
		
		if trigger = '1' then -- not pressed down, enable should be on, meaning alarm is on
		Enable <= '1';
      else -- pressed down
		
		
		
		Enable <='0';
          
      end if;
end if;
    end process;

Process (Enable, slowclock)-- use a slow clock for this process as this is display for led
Begin

If Enable = '1' And slowclock ='1' Then -- if the enable is 1 and the slowclock ticks to 1, then all leds should turn on 

 led <= ( Others =>'1' ); -- then all coloirs are on, just for notification purposes
 
 Else
 led <= ( Others =>'0' );
 End If;
    
	 End Process;
	 
	 


END Behavioral;

