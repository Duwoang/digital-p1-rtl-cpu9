# Toolchain
- OS: Windows 11 Pro (build 26300), WSL2 Ubuntu 24.04
- Verilator 5.020 (Debian 5.020-1), GNU Make 4.3
- Git 2.55.0.windows.5, VS Code 1.147.0, GTKWave 3.3.116, Python 3.12.3
- Quartus Prime 18.1: Analysis & Synthesis (Labs 1–6) and Fitter / Timing Analyzer (Labs 5–6) on the DE10-Standard Cyclone V device (`5CSXFC6D6F31C6`). No physical board was available, so nothing was programmed to hardware.
- Timing constraint: `constraints/top_sys_50mhz.sdc` (50 MHz clock, shared by Lab 5 and Lab 6).
- Evidence scope: functional simulation (Verilator 5.020) and FPGA Analysis & Synthesis / STA (Quartus Prime 18.1); no board results.

Run: `make sim D=<lab> T=<tb>` | `make regress`
