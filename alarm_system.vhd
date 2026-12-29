LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY alarm_system IS
    PORT (
        CLOCK_50 : IN  STD_LOGIC;
        KEY      : IN  STD_LOGIC_VECTOR(3 DOWNTO 0); --- 3 
        SW       : IN  STD_LOGIC_VECTOR(9 DOWNTO 0); -- switches
        LEDR     : OUT STD_LOGIC_VECTOR(9 DOWNTO 0); -- led
        HEX0     : OUT STD_LOGIC_VECTOR(6 DOWNTO 0); -- second ones	
        HEX1     : OUT STD_LOGIC_VECTOR(6 DOWNTO 0); -- second tens
        HEX2     : OUT STD_LOGIC_VECTOR(6 DOWNTO 0); -- minute ones
        HEX3     : OUT STD_LOGIC_VECTOR(6 DOWNTO 0); -- minute tens
        HEX4     : OUT STD_LOGIC_VECTOR(6 DOWNTO 0); -- hours ones
        HEX5     : OUT STD_LOGIC_VECTOR(6 DOWNTO 0)  -- hours tens
    );
END alarm_system;

ARCHITECTURE structural OF alarm_system IS

    -- instamtiate all files
    COMPONENT PreScale IS
        GENERIC (Data_Width : Integer := 25);
        PORT( Clkin : IN STD_LOGIC; Clkout : OUT STD_LOGIC );
    END COMPONENT;

    COMPONENT edge_detection IS
        PORT ( Clk_in : IN STD_LOGIC; button_in : IN STD_LOGIC; counter : OUT STD_LOGIC );
    END COMPONENT;

    COMPONENT DigitalClockControl IS
        PORT(
            InClock, InReset, InSoftReset, InModeBtn, InSetBtn, InIncBtn, Tick_1s : IN std_logic;
            OutHours, OutAlarmHours : OUT std_logic_vector(4 downto 0);
            OutMinutes, OutSeconds, OutAlarmMinutes, OutAlarmSeconds : OUT std_logic_vector(5 downto 0);
            OutState : OUT std_logic_vector(1 downto 0);
            OutAlarmActive : OUT std_logic
        );
    END COMPONENT;

    COMPONENT alarm_notification IS
        PORT ( led : OUT STD_LOGIC_VECTOR (9 DOWNTO 0); trigger : IN STD_LOGIC; Inclock : IN STD_LOGIC );
    END COMPONENT;

    COMPONENT display IS
        PORT ( SW : IN STD_LOGIC_VECTOR (9 DOWNTO 0); LEDR : OUT STD_LOGIC_VECTOR (9 DOWNTO 0); HEX0 : OUT STD_LOGIC_VECTOR (6 DOWNTO 0); KEY : IN STD_LOGIC_VECTOR (3 DOWNTO 0); CLOCK_50 : IN STD_LOGIC );
    END COMPONENT;
	 
	 COMPONENT BCD_Converter IS
        PORT(binary : IN STD_LOGIC_VECTOR(5 DOWNTO 0); 
		  tens   : OUT STD_LOGIC_VECTOR(3 DOWNTO 0);
        ones   : OUT STD_LOGIC_VECTOR(3 DOWNTO 0)
        );
    END COMPONENT;


    
    SIGNAL tick_1s        : STD_LOGIC;
    SIGNAL tick_1s_reg   : STD_LOGIC := '0';
    SIGNAL tick_1s_pulse : STD_LOGIC := '0';

    SIGNAL mode_pulse     : STD_LOGIC;
    SIGNAL set_pulse      : STD_LOGIC;
    SIGNAL inc_pulse      : STD_LOGIC;
    SIGNAL stop_pulse     : STD_LOGIC;
    SIGNAL alarm_status   : STD_LOGIC;
    SIGNAL state_sig      : STD_LOGIC_VECTOR(1 DOWNTO 0);

    SIGNAL dummy_ledr     : STD_LOGIC_VECTOR(9 DOWNTO 0);
    SIGNAL dummy_hex0     : STD_LOGIC_VECTOR(6 DOWNTO 0);

    -- Raw Clock & Alarm Signals from FSM
    SIGNAL hours_sig, alarm_hours_sig         : STD_LOGIC_VECTOR(4 DOWNTO 0);
    SIGNAL minutes_sig, alarm_minutes_sig     : STD_LOGIC_VECTOR(5 DOWNTO 0);
    SIGNAL seconds_sig, alarm_seconds_sig     : STD_LOGIC_VECTOR(5 DOWNTO 0);

    -- Multiplexed Signals Sent to Display
    SIGNAL display_hours   : STD_LOGIC_VECTOR(4 DOWNTO 0);
    SIGNAL display_minutes : STD_LOGIC_VECTOR(5 DOWNTO 0);
    SIGNAL display_seconds : STD_LOGIC_VECTOR(5 DOWNTO 0);

    -- BCD Digit Signals
    SIGNAL h_tens, h_ones : STD_LOGIC_VECTOR(3 DOWNTO 0);
    SIGNAL m_tens, m_ones : STD_LOGIC_VECTOR(3 DOWNTO 0);
    SIGNAL s_tens, s_ones : STD_LOGIC_VECTOR(3 DOWNTO 0);

BEGIN

    -- 1. Create 1-second tick & pulse generator
    Tick_Generator: PreScale 
        GENERIC MAP (Data_Width => 25)
        PORT MAP (Clkin => CLOCK_50, Clkout => tick_1s);

    PROCESS(CLOCK_50)
    BEGIN
        IF rising_edge(CLOCK_50) THEN
            tick_1s_reg   <= tick_1s;
            tick_1s_pulse <= tick_1s AND NOT tick_1s_reg;
        END IF;
    END PROCESS;

    -- 2. Active-LOW Button Edge Detectors
    -- Change them back to raw KEY inputs:
Edge_Mode: edge_detection PORT MAP(Clk_in => CLOCK_50, button_in => KEY(0), counter => mode_pulse);
Edge_Set:  edge_detection PORT MAP(Clk_in => CLOCK_50, button_in => KEY(1), counter => set_pulse);
Edge_Inc:  edge_detection PORT MAP(Clk_in => CLOCK_50, button_in => KEY(2), counter => inc_pulse);
Edge_Stop: edge_detection PORT MAP(Clk_in => CLOCK_50, button_in => KEY(3), counter => stop_pulse);


    Clock_FSM: DigitalClockControl 
        PORT MAP(
            InClock         => CLOCK_50, -- in clock is always the clock50
            InReset         => SW(9), -- make the reset to switch 9
            InSoftReset     => stop_pulse,
            InModeBtn       => mode_pulse,
            InSetBtn        => set_pulse,
            InIncBtn        => inc_pulse,
            Tick_1s         => tick_1s_pulse,
            OutHours        => hours_sig,
            OutMinutes      => minutes_sig,
            OutSeconds      => seconds_sig,
            OutAlarmHours   => alarm_hours_sig,
            OutAlarmMinutes => alarm_minutes_sig,
            OutAlarmSeconds => alarm_seconds_sig,
            OutState        => state_sig,
            OutAlarmActive  => alarm_status
        );


    Alarm_Output: alarm_notification  -- instantiate the leds, since we our notifaction is using leds
        PORT MAP(
            led     => LEDR, trigger => alarm_status, Inclock => CLOCK_50);
    
    Display_Output: display
        PORT MAP(SW       => SW,LEDR     => dummy_ledr, HEX0=> dummy_hex0,KEY=> KEY,CLOCK_50 => CLOCK_50);

    
    display_hours   <= alarm_hours_sig   WHEN state_sig = "10" ELSE hours_sig;
    display_minutes <= alarm_minutes_sig WHEN state_sig = "10" ELSE minutes_sig;
    display_seconds <= alarm_seconds_sig WHEN state_sig = "10" ELSE seconds_sig;

   BCD_Minutes : BCD_Converter
PORT MAP(
    binary => display_minutes,
    tens   => m_tens,
    ones   => m_ones
);

BCD_Seconds : BCD_Converter
PORT MAP(
    binary => display_seconds,
    tens   => s_tens,
    ones   => s_ones
);

BCD_Hours : BCD_Converter
PORT MAP(
    binary => '0' & display_hours,
    tens   => h_tens,
    ones   => h_ones
);

-- HEX5 and HEX4 display hours
-- HEX3 and HEX2 display minutes
-- HEX1 and HEX0 display seconds
-- port maps for displays
   Dec_H5 : display PORT MAP (SW => "000000" & h_tens, LEDR => OPEN, HEX0 => HEX5, KEY => KEY, CLOCK_50 => CLOCK_50);

	Dec_H4 : display PORT MAP ( SW => "000000" & h_ones, LEDR => OPEN, HEX0 => HEX4, KEY => KEY, CLOCK_50 => CLOCK_50); 

	Dec_H3 : display PORT MAP (SW => "000000" & m_tens, LEDR => OPEN, HEX0 => HEX3, KEY => KEY, CLOCK_50 => CLOCK_50);

	Dec_H2 : display PORT MAP (SW => "000000" & m_ones, LEDR => OPEN, HEX0 => HEX2, KEY => KEY, CLOCK_50 => CLOCK_50);

	Dec_H1 :display PORT MAP (SW => "000000" & s_tens, LEDR => OPEN, HEX0 => HEX1, KEY => KEY, CLOCK_50 => CLOCK_50);

	Dec_H0 : display 
	PORT MAP (SW => "000000" & s_ones, LEDR => OPEN, HEX0 => HEX0, KEY => KEY, CLOCK_50 => CLOCK_50);
	END Structural;