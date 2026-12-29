# FPGA Digital Alarm Clock

A 24-hour alarm clock written in VHDL for the DE10-Lite FPGA board. Six seven-segment displays show `HH:MM:SS`, and ten red LEDs flash when the clock matches the alarm. Group 23 developed the design in Quartus Prime and demonstrated it on hardware.

> **Timing issue** — At 50 MHz, [PreScale.vhd](src/PreScale.vhd) produces a rising edge every 33,554,432 cycles (0.671 seconds). The displayed clock runs about 49% fast. Accurate timekeeping requires 50,000,000 cycles between ticks.

## Project files

| Folder | Contents |
| --- | --- |
| [src/](src/) | Seven synthesizable VHDL modules. Start with [alarm_system.vhd](src/alarm_system.vhd). |
| [testbenches/](testbenches/) | Four component simulations |
| [docs/waveforms/](docs/waveforms/) | Waveform screenshots from the simulations |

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

[alarm_system.vhd](src/alarm_system.vhd) connects the 50 MHz clock, controls, displays and LEDs.

1. **Timing and input** — The top level turns each rising edge of the prescaler output into a single-cycle pulse. Four instances of [edge_detection.vhd](src/edge_detection.vhd) convert button inputs into control pulses.
2. **Time and alarm** — The three-state controller in [DigitalClockControl.vhd](src/DigitalClockControl.vhd) stores the current time and alarm separately, handles rollover from `23:59:59` to `00:00:00`, and checks for a match on a tick.
3. **Display** — [BCD_Converter.vhd](src/BCD_Converter.vhd) splits each field into tens and ones. [display.vhd](src/display.vhd) drives the six digits, from hours on HEX5–HEX4 to seconds on HEX1–HEX0.
4. **Notification** — [alarm_notification.vhd](src/alarm_notification.vhd) uses a second prescaler instance to flash the LEDs while the alarm is active.

## Rebuilding in Quartus Prime

1. Add all seven design files from `src/` to a Quartus Prime project. Exclude the four `*_tb.vhd` simulation files from synthesis.
2. Select the target FPGA and set `alarm_system` as the top-level entity. Recreate the pin assignments and clock constraints. The original Quartus project and constraints are absent.
3. Check how the four logical button inputs map to the available hardware before programming the board.
4. For accurate timekeeping, adjust the timebase and verify a one-second interval between tick pulses in simulation.

## Verification

The report describes a hardware demonstration and integrated testing of the controller.

### Simulation waveforms

#### [Prescaler](testbenches/prescale_tb.vhd)

The testbench uses a 3-bit counter so the output repeats every eight input cycles. The hardware design uses 25 bits.

![Input clock and divided output](docs/waveforms/prescaleTB.png)

#### [Button edge detection](testbenches/edge_detection_tb.vhd)

![Clock, simulated button input and detector output](docs/waveforms/edgeTB.png)

#### [Binary to BCD conversion](testbenches/bcd_coverter_tb.vhd)

The transition from 9 to 10 shows the ones digit returning to zero as the tens digit increments.

![Binary input and separate tens and ones digits](docs/waveforms/BCDtb.png)

#### [Alarm notification](testbenches/alarm_notification_tb.vhd)

![Clock and trigger signals with the ten-bit LED output](docs/waveforms/WaveformAlarmTB.png)

### Controller checks

For a repeatable controller test, check midnight rollover, paused timekeeping in both editing modes, alarm matching and dismissal, and hard reset.
