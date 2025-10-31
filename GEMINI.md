# Gemini Workspace Context: FPGA Template

This document provides context for the `fpga_template` project, an FPGA design for the Tang Nano 9K board.

## Project Overview

This project is a template for creating FPGA designs. It includes a top-level module (`fpga_template_top`) that instantiates several common peripherals:

*   **I2C Interface:** For communicating with I2C devices.
*   **UART Interface:** For serial communication with a host computer.
*   **PWM Generator:** For generating pulse-width modulated signals.
*   **Register Bank:** For controlling the FPGA's functionality from a host computer.

The project is configured for the Tang Nano 9K board and uses open-source tools for synthesis, place and route, and programming.

## Building and Running

The project is built using `make`. The following commands are available:

*   `make build`: Synthesize, place and route, and generate the bitstream.
*   `make flash`: Flash the bitstream to the FPGA's non-volatile memory.
*   `make load`: Load the bitstream to the FPGA's volatile memory.
*   `make clean`: Remove all build artifacts.

The `BOARD` variable in the `digital/fpga_template/makefile` can be changed to target other boards.

## Development Conventions

### Hardware Development

*   The main source files are located in the `digital` directory.
*   The top-level module is `digital/fpga_template/fpga_template.sv`.
*   The register bank is defined in `digital/rb_fpga_template/rb_fpga_template.sv` and is auto-generated.
*   The `sv2v` tool is used to convert SystemVerilog to Verilog.

### Software Development

*   Python tools for interacting with the FPGA are located in the `python_tools` directory.
*   The `fpga_uart_interface.py` script provides a Python class for communicating with the FPGA over UART.
*   The communication protocol is documented in the `fpga_uart_interface.py` script.
*   The register map is also documented in the `fpga_uart_interface.py` script.

### Testing

*   The `python_tools` directory contains several test scripts, including `test_led_blink.py` and `test_simple_uart.py`.
*   The `cocotb` framework is mentioned in the `README.md` file, but no `cocotb` testbenches are included in the project.

## HDMI/DVI Interface

This project includes an HDMI/DVI interface that can be used to output video signals. The interface is implemented using the `hdmi_output_5x.v` module, which uses a 5x serialization architecture with `OSER10` primitives for serialization and `TLVDS_OBUF` or `ELVDS_OBUF` primitives for LVDS output.

### Primitives

*   **`OSER10`:** This primitive is used to serialize the 10-bit TMDS data into a single bitstream. It is instantiated in the `hdmi_output_5x.v` module.
*   **`TLVDS_OBUF` and `ELVDS_OBUF`:** These primitives are used to convert the single-ended output of the serializers into differential signals for the HDMI connector. The `TLVDS_OBUF` primitive is used for boards with true LVDS support, such as the Tang Nano 20K. The `ELVDS_OBUF` primitive is used for boards with emulated LVDS support, such as the Tang Nano 9K. The instantiation of these primitives is done in the top-level module `fpga_template_top.sv`.

### `.cst` File Configuration

The `.cst` file is used to specify the pin locations and I/O standards for the HDMI interface. The following is an example of the `.cst` file configuration for the Tang Nano 20K:

```
IO_LOC  "tmds_clk_p" 33;
IO_PORT "tmds_clk_p" IO_TYPE=LVDS25;
IO_LOC  "tmds_clk_n" 34;
IO_PORT "tmds_clk_n" IO_TYPE=LVDS25;

IO_LOC  "tmds_d0_p" 35;
IO_PORT "tmds_d0_p" IO_TYPE=LVDS25;
IO_LOC  "tmds_d0_n" 36;
IO_PORT "tmds_d0_n" IO_TYPE=LVDS25;

IO_LOC  "tmds_d1_p" 37;
IO_PORT "tmds_d1_p" IO_TYPE=LVDS25;
IO_LOC  "tmds_d1_n" 38;
IO_PORT "tmds_d1_n" IO_TYPE=LVDS25;

IO_LOC  "tmds_d2_p" 39;
IO_PORT "tmds_d2_p" IO_TYPE=LVDS25;
IO_LOC  "tmds_d2_n" 40;
IO_PORT "tmds_d2_n" IO_TYPE=LVDS25;
```
