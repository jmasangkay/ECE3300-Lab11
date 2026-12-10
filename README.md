
# ECE 3300 - Lab 11: Morse Code to ASCII

## Overview
The purpose of this lab is to convert Morse code into ASCII characters using Verilog and the Nexys A7-100T FPGA board. The decoded characters are stored in a FIFO buffer and displayed as hexadecimal values on the seven-segment display.

## Design Components
- Morse code decoder
- 5-bit shift register
- 3-bit symbol counter
- Synchronous ROM lookup table
- ASCII FIFO buffer
- Seven-segment display
- Button debouncing
- Top-level module

## Morse Code Decoder Block Diagram

![Morse Code Decoder Block Diagram](Diagram/Morse%20Code%20Decoder%20Block%20Diagram.png)

## Board Controls

| Button | Function |
|---|---|
| BTNC | Enter dots and dashes |
| BTND | Reset the system |
| BTNR | Read the next ASCII character |
| LED0 | FIFO empty indicator |
| LED1 | FIFO full indicator |


## Simulation Results

### Part 1: Morse Decoder (morse_decoder_2_tb.v)

![Simulation 1](Simulations/Simulation_Lab%2011/Screenshot%202026-12-09%20180314.png)

![Simulation 2](Simulations/Simulation_Lab%2011/Screenshot%202026-12-09%20180345.png)

### Part 2: 5-bit Shift Register (shift_register_5bit_tb.v)

![Simulation 1](Simulations/Simulation_Lab%2011/Screenshot%202026-12-09%20180757.png)

![Simulation 2](Simulations/Simulation_Lab%2011/Screenshot%202026-12-09%20180829.png)

### Part 3: Symbol Counter (symbol_counter_tb.v)

![Simulation 1](Simulations/Simulation_Lab%2011/Screenshot%202026-12-09%20181152.png)

![Simulation 2](Simulations/Simulation_Lab%2011/Screenshot%202026-12-09%20181208.png)

### Part 4: Synchronous ROM (synch_rom_tb.v)

![Simulation 1](Simulations/Simulation_Lab%2011/Screenshot%202026-12-09%20182015.png)

![Simulation 2](Simulations/Simulation_Lab%2011/Screenshot%202026-12-09%20182030.png)

### Part 5: ASCII FIFO Buffer (ascii_fifo_tb.v)

![Simulation 1](Simulations/Simulation_Lab%2011/Screenshot%202026-12-09%20182511.png)

![Simulation 2](Simulations/Simulation_Lab%2011/Screenshot%202026-12-09%20182524.png)

### Part 6: Top-Level Integration (morse_ascii_top_tb.v)

![Simulation 1](Simulations/Simulation_Lab%2011/Screenshot%202026-12-09%20182851.png)

![Simulation 2](Simulations/Simulation_Lab%2011/Screenshot%202026-12-09%20182918.png)


## FPGA Testing Results

| Character | Morse Code | ASCII (Hex) | Result |
|---|---|---|---|
| E | . | 45 | Passed |
| T | - | 54 | Passed |
| A | .- | 41 | Passed |
| S | ... | 53 | Passed |
| Space | Word Gap | 20 | Passed |

## Video Demonstration

[Watch Lab 11 FPGA Demonstration](https://drive.google.com/file/d/1bZcv38W_R5ou-Szaby0G3xSMcckgc2rh/view?usp=drivesdk)

## Software and Hardware
- Vivado 2022.2
- Verilog HDL
- Nexys A7-100T FPGA

## Conclusion
This lab demonstrated how Morse code can be converted into ASCII using a shift register, counter, ROM lookup table, and FIFO buffer. The decoded ASCII values were successfully displayed on the FPGA's seven-segment display for the verified inputs. This design provides the foundation for UART communication in Lab 12.
