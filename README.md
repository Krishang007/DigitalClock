# FPGA Digital Alarm Clock

A 24-hour alarm clock written in VHDL for the DE10-Lite FPGA board. Six seven-segment displays show `HH:MM:SS`, and ten red LEDs flash when the clock matches the alarm. Group 23 developed the design in Quartus Prime and demonstrated it on hardware.

> **Build status** — The project report lists 11 VHDL files. This repository contains nine. The full design needs `PreScale.vhd` for timekeeping and LED flashing. Its testbench, `prescale_tb.vhd`, is also missing.

## Using the clock

Press **Mode** to cycle through **Display Time → Set Time → Set Alarm → Display Time**. The clock advances only in Display Time mode. Both editing modes pause timekeeping.

| VHDL input | Action |
| --- | --- |
| `KEY(0)` | Change mode |
| `KEY(1)` | Cycle through hours, minutes and seconds while editing |
| `KEY(2)` | Increment the selected field, wrapping hours after 23 and minutes or seconds after 59 |
| `KEY(3)` | Stop the flashing alarm without clearing the time |
| `SW(9)` | Reset both times to midnight and return to Display Time |

To set an alarm, enter Set Alarm. The display switches to the stored alarm time. Select and increment each field, then press Mode to show the current time and resume counting.

## How it works

[alarm_system.vhd](alarm_system.vhd) connects the 50 MHz clock, controls, displays and LEDs.

1. **Timing and input** — The top level turns each rising edge of the prescaler output into a single-cycle pulse. Four instances of [edge_detection.vhd](edge_detection.vhd) convert button inputs into control pulses.
2. **Time and alarm** — The three-state controller in [DigitalClockControl.vhd](DigitalClockControl.vhd) stores the current time and alarm separately, handles rollover from `23:59:59` to `00:00:00`, and checks for a match on a tick.
3. **Display** — [BCD_Converter.vhd](BCD_Converter.vhd) splits each field into tens and ones. [display.vhd](display.vhd) drives the six digits, from hours on HEX5–HEX4 to seconds on HEX1–HEX0.
4. **Notification** — [alarm_notification.vhd](alarm_notification.vhd) uses a second prescaler instance to flash the LEDs while the alarm is active.

## Rebuilding in Quartus Prime

1. Restore `PreScale.vhd` and add it alongside the six design files above. Keep the testbenches out of synthesis.
2. Select the target FPGA and set `alarm_system` as the top-level entity. Recreate the pin assignments and clock constraints. The original Quartus project and constraints are absent.
3. Check how the four logical button inputs map to the available hardware before programming the board.
4. Verify the tick interval in simulation. At 50 MHz, successive one-second pulses must be 50,000,000 cycles apart. Using only the high bit of a free-running 25-bit counter as described in the report would give about 0.671 seconds between rising edges.

## Verification

The report describes a hardware demonstration and integrated testing of the controller. The repository includes component testbenches for [BCD conversion](bcd_coverter_tb.vhd), [button edges](edge_detection_tb.vhd) and [alarm notification](alarm_notification_tb.vhd). The notification test also requires the missing prescaler.

For a repeatable controller test, check midnight rollover, paused timekeeping in both editing modes, alarm matching and dismissal, and hard reset.
