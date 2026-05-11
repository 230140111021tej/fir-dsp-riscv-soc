# FIR DSP Accelerator integrated with PicoRV32 RISC-V SoC

## Overview

This project implements a fixed-point FIR DSP accelerator integrated into a PicoRV32 RISC-V SoC using Wishbone-compatible memory-mapped communication.

## Features

- 8-tap FIR filter
- Fixed-point DSP datapath
- PicoRV32 integration
- Memory-mapped FIR peripheral
- Wishbone-style interface
- Software-controlled FIR transactions
- GTKWave verification

## Project Structure

- rtl/ -> RTL source
- tb/ -> Testbenches
- sw/ -> RISC-V firmware
- sim/ -> Simulation outputs

## Tools Used

- Icarus Verilog
- GTKWave
- RISC-V GCC Toolchain

## Author

Tejas
