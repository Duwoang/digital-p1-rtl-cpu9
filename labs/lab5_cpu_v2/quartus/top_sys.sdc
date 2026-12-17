# top_sys.sdc — ràng buộc clock cho Lab 5 (đề: mạch phải chạy ở 50 MHz).
# Thêm file này vào project Quartus (Assignments > Settings > Timing Analyzer > SDC files).
create_clock -name CLOCK_50 -period 20.000 [get_ports {Clock}]
derive_clock_uncertainty
# Run (SW9) và Resetn (KEY0) là tín hiệu bất đồng bộ từ người bấm: Run đi qua sync2.
# Không thêm set_false_path / set_input_delay khi chưa hiểu tác dụng; ghi lại báo cáo Fmax và slack vào results/.
