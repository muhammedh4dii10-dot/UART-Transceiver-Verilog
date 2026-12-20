# UART Transceiver Design using Verilog HDL

## Project Overview

This project implements a UART (Universal Asynchronous Receiver/Transmitter) transceiver using Verilog HDL in Xilinx Vivado 2023.2.

The design consists of separate transmitter and receiver modules integrated into a single top-level module. An internal loopback connection is used to connect the transmitter output to the receiver input, allowing the complete design to be verified through simulation.

## Objectives

- Design a UART transmitter using Verilog HDL.
- Design a UART receiver using Verilog HDL.
- Integrate both modules into a single transceiver.
- Understand UART serial communication at the RTL level.
- Verify data transmission and reception through simulation.
- Explore FPGA synthesis and timing reports using Vivado.

## Design Architecture

The project contains three main RTL modules:

1. **UART Transmitter (`uart_tx.v`)**
   - Uses a finite state machine (FSM).
   - Transmits 8-bit data serially.
   - Sends the least significant bit (LSB) first.
   - Generates start and stop bits.
   - Provides a busy signal during transmission.

2. **UART Receiver (`uart_rx.v`)**
   - Uses a two-stage synchronizer for the incoming serial signal.
   - Detects and validates the start bit.
   - Samples eight data bits.
   - Checks the stop bit.
   - Generates an `rx_valid` signal when received data is ready.

3. **UART Transceiver (`uart_transceiver.v`)**
   - Integrates the transmitter and receiver.
   - Connects the transmitter output internally to the receiver input.
   - Provides a loopback arrangement for verification.

## Tools and Technologies

- **HDL:** Verilog
- **Design and Simulation:** Xilinx Vivado 2023.2
- **Target Device:** Kintex-7 (`xc7k70tfbv676-1`)
- **Verification:** Behavioral Simulation
- **Synthesis:** Vivado Synthesis

## Simulation and Verification

The complete transceiver was tested using a Verilog testbench.

The testbench uses `CLKS_PER_BIT = 16` to make simulation faster. The RTL default parameter is 5208.

Four data patterns were transmitted and received through the internal loopback connection.

| Transmitted Data | Received Data | Result |
|---|---|---|
| `0xA5` | `0xA5` | PASS |
| `0x55` | `0x55` | PASS |
| `0xFF` | `0xFF` | PASS |
| `0x00` | `0x00` | PASS |

**Simulation Result:** All four test cases passed successfully. The received data matched the transmitted data.

## Synthesis Results

The design was synthesized using Xilinx Vivado.

| Resource | Utilization |
|---|---:|
| Slice LUTs | 81 |
| Slice Registers | 75 |
| Slices | 40 |
| Block RAM | 0 |
| DSP | 0 |
| BUFGCTRL | 1 |

The design uses a small amount of the available FPGA resources.

## Timing Analysis

The timing analysis was performed with a 10 ns clock constraint (100 MHz).

| Timing Parameter | Result |
|---|---:|
| WNS (Setup Slack) | +6.435 ns |
| TNS | 0.000 ns |
| WHS (Hold Slack) | +0.165 ns |
| THS | 0.000 ns |

No setup or hold failing endpoints were reported in the available timing analysis.

**Note:** External input and output delay constraints have not been defined. Therefore, these results should not be interpreted as complete external I/O timing closure.

## Project Structure

```text
UART-Transceiver-Verilog/
│
├── rtl/
│   ├── uart_tx.v
│   ├── uart_rx.v
│   └── uart_transceiver.v
│
├── testbench/
│   ├── uart_tx_tb.v
│   ├── uart_rx_tb.v
│   └── uart_transceiver_tb.v
│
├── constraints/
│   └── uart_transceiver.xdc
│
├── docs/
│   ├── images/
│   ├── reports/
│   └── waveforms/
│
├── .gitignore
└── README.md
```

## Limitations

- The design has been verified through behavioral simulation and synthesis.
- Physical FPGA hardware testing has not been performed.
- The current transceiver uses an internal loopback connection rather than an external UART interface.
- External I/O timing constraints have not been fully defined.

## Future Improvements

- Add an external RX input for communication with another UART device.
- Test the design on physical FPGA hardware.
- Explore configurable baud-rate settings.
- Extend verification with additional test cases and error conditions.
- Improve timing constraints and verification coverage.

## Learning Outcomes

Through this project, I gained practical experience in:

- Writing and integrating Verilog RTL modules.
- Designing FSM-based digital circuits.
- Understanding UART transmission and reception.
- Creating testbenches and debugging simulation results.
- Analysing FPGA resource utilization and timing reports in Vivado.

---

**Project Status:** RTL simulation and synthesis completed successfully.