# Toolchain
- OS: Windows 11 Pro (build 26300), WSL2 Ubuntu 24.04
- Verilator 5.020 (Debian 5.020-1), GNU Make 4.3
- Git 2.55.0.windows.5, VS Code 1.147.0, GTKWave 3.3.116, Python 3.12.3
- Quartus Prime 18.1 — Analysis & Synthesis (Lab 1–6) và Fitter / Timing Analyzer (Lab 5–6) trên chip DE10-Standard Cyclone V (`5CSXFC6D6F31C6`); KHÔNG có board thật nên chưa nạp phần cứng.
- Phạm vi bằng chứng: mô phỏng chức năng (Verilator 5.020) và FPGA Analysis & Synthesis / STA (Quartus Prime 18.1, không có kết quả trên board).
Run: make sim D=<lab> T=<tb> | make regress
