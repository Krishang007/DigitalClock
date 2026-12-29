# Digital Clock

A VHDL alarm clock that displays hours, minutes and seconds on six seven-segment displays. The top-level entity is `alarm_system` in [alarm_system.vhd](alarm_system.vhd).

## Controls

| Input | Function |
| --- | --- |
| KEY(0) | Cycle through display, set time and set alarm modes |
| KEY(1) | Select the field to edit |
| KEY(2) | Increment the selected field |
| KEY(3) | Stop the alarm |
| SW(9) | Reset the clock |

## Building and testing

The design expects a 50 MHz input clock. Supply the missing `PreScale` component for the one-second tick and configure pin assignments for your FPGA board before building the full design.

The three `*_tb.vhd` files are simulation testbenches for BCD conversion, edge detection and alarm notification.
