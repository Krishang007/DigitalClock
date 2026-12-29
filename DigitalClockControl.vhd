--FSM for digital clock Project
-- group 23
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity DigitalClockControl is
    port(
        InClock     : in  std_logic; -- clock input
        InReset     : in  std_logic; -- hard reset
        InSoftReset : in  std_logic; -- stops alarm
		  
		-- the threee buttons lets the user chose ans select fileds they want to use 
        InModeBtn   : in  std_logic; -- change mode
        InSetBtn    : in  std_logic; -- select field
        InIncBtn    : in  std_logic; -- increment field
		
        Tick_1s     : in  std_logic; -- 1 second pulse

        OutHours    : out std_logic_vector(4 downto 0);
        OutMinutes  : out std_logic_vector(5 downto 0);
        OutSeconds  : out std_logic_vector(5 downto 0);

        OutAlarmHours   : out std_logic_vector(4 downto 0);
        OutAlarmMinutes : out std_logic_vector(5 downto 0);
        OutAlarmSeconds : out std_logic_vector(5 downto 0);

        OutState       : out std_logic_vector(1 downto 0);
        OutAlarmActive : out std_logic
    );
end DigitalClockControl;

architecture Behavioral of DigitalClockControl is

    type state_type is (DISPLAY_TIME, SET_TIME, SET_ALARM);
    signal current_state, next_state : state_type;

    type field_type is (HOURS_FIELD, MINUTES_FIELD, SECONDS_FIELD);
    signal selected_field : field_type;

    signal hours, alarm_hours     : integer range 0 to 23;
    signal minutes, alarm_minutes : integer range 0 to 59;
    signal seconds, alarm_seconds : integer range 0 to 59;

    signal alarm_active : std_logic;

begin

    -- state register: hard/soft reset both return to DISPLAY_TIME
    process(InClock, InReset)
    begin
        if InReset = '1' then
            current_state <= DISPLAY_TIME;
        elsif rising_edge(InClock) then
            if InSoftReset = '1' then
                current_state <= DISPLAY_TIME;
            else
                current_state <= next_state;
            end if;
        end if;
    end process;

    -- next state: DISPLAY_TIME -> SET_TIME -> SET_ALARM -> DISPLAY_TIME
    process(current_state, InModeBtn)
    begin
        next_state <= current_state; -- default hold
        case current_state is
            when DISPLAY_TIME =>
                if InModeBtn = '1' then next_state <= SET_TIME; end if;
            when SET_TIME =>
                if InModeBtn = '1' then next_state <= SET_ALARM; end if;
            when SET_ALARM =>
                if InModeBtn = '1' then next_state <= DISPLAY_TIME; end if;
        end case;
    end process;

    -- output encoding: 00 = display, 01 = set time, 10 = set alarm
    process(current_state)
    begin
        case current_state is
            when DISPLAY_TIME => OutState <= "00";
            when SET_TIME     => OutState <= "01";
            when SET_ALARM    => OutState <= "10";
        end case;
    end process;

    -- timekeeping + set logic
    process(InClock, InReset)
    begin
        if InReset = '1' then
            hours <= 0; minutes <= 0; seconds <= 0;
            alarm_hours <= 0; alarm_minutes <= 0; alarm_seconds <= 0;
            selected_field <= HOURS_FIELD;
            alarm_active <= '0';

        elsif rising_edge(InClock) then

            if InSoftReset = '1' then
                alarm_active <= '0';
            else

                -- normal ticking, only while displaying time
                if current_state = DISPLAY_TIME then
                    if Tick_1s = '1' then
                        if seconds = 59 then
                            seconds <= 0;
                            if minutes = 59 then
                                minutes <= 0;
                                if hours = 23 then
                                    hours <= 0;
                                else
                                    hours <= hours + 1;
                                end if;
                            else
                                minutes <= minutes + 1;
                            end if;
                        else
                            seconds <= seconds + 1;
                        end if;
                    end if;

                -- set time mode
                elsif current_state = SET_TIME then
                    if InSetBtn = '1' then
                        case selected_field is
                            when HOURS_FIELD   => selected_field <= MINUTES_FIELD;
                            when MINUTES_FIELD => selected_field <= SECONDS_FIELD;
                            when SECONDS_FIELD => selected_field <= HOURS_FIELD;
                        end case;
                    elsif InIncBtn = '1' then
                        case selected_field is
                            when HOURS_FIELD =>
                                if hours = 23 then hours <= 0; else hours <= hours + 1; end if;
                            when MINUTES_FIELD =>
                                if minutes = 59 then minutes <= 0; else minutes <= minutes + 1; end if;
                            when SECONDS_FIELD =>
                                if seconds = 59 then seconds <= 0; else seconds <= seconds + 1; end if;
                        end case;
                    end if;

                -- set alarm mode
                elsif current_state = SET_ALARM then
                    if InSetBtn = '1' then
                        case selected_field is
                            when HOURS_FIELD   => selected_field <= MINUTES_FIELD;
                            when MINUTES_FIELD => selected_field <= SECONDS_FIELD;
                            when SECONDS_FIELD => selected_field <= HOURS_FIELD;
                        end case;
                    elsif InIncBtn = '1' then
                        case selected_field is
                            when HOURS_FIELD =>
                                if alarm_hours = 23 then alarm_hours <= 0; else alarm_hours <= alarm_hours + 1; end if;
                            when MINUTES_FIELD =>
                                if alarm_minutes = 59 then alarm_minutes <= 0; else alarm_minutes <= alarm_minutes + 1; end if;
                            when SECONDS_FIELD =>
                                if alarm_seconds = 59 then alarm_seconds <= 0; else alarm_seconds <= alarm_seconds + 1; end if;
                        end case;
                    end if;
                end if;

                -- alarm trigger: current time matches alarm time
                if (hours = alarm_hours) and (minutes = alarm_minutes) and (seconds = alarm_seconds) and (Tick_1s = '1') then
                    alarm_active <= '1';
                end if;

            end if;
        end if;
    end process;

    OutHours   <= std_logic_vector(to_unsigned(hours, 5));
    OutMinutes <= std_logic_vector(to_unsigned(minutes, 6));
    OutSeconds <= std_logic_vector(to_unsigned(seconds, 6));

    OutAlarmHours   <= std_logic_vector(to_unsigned(alarm_hours, 5));
    OutAlarmMinutes <= std_logic_vector(to_unsigned(alarm_minutes, 6));
    OutAlarmSeconds <= std_logic_vector(to_unsigned(alarm_seconds, 6));

    OutAlarmActive <= alarm_active;

end Behavioral;