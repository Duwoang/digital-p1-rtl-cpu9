# Toolchain
- OS: Windows 11 Pro (build 26300), WSL2 Ubuntu 24.04
- Verilator 5.020 (Debian 5.020-1), GNU Make 4.3
- Git 2.55.0.windows.5, VS Code 1.147.0, GTKWave 3.3.116, Python 3.12.3
- Quartus Prime 18.1 — dùng cho RTL Viewer/timing nếu cần; device family: DE10-Standard (Cyclone V) chỉ là target theo đề, KHÔNG có board thật → chưa chạy trên phần cứng
- Phạm vi bằng chứng: chỉ mô phỏng (Verilator). Chưa có kết quả trên board hay timing closure.
Run: make sim D=<lab> T=<tb> | make regress