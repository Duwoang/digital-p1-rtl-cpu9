# top_sys_50mhz.sdc: clock constraint for the Lab 5 (CPU V2) and Lab 6 (CPU V3) systems.
# The handout requires the circuit to run at 50 MHz (DE10-Standard CLOCK_50).
# Used by scripts/quartus_map_all.ps1; in the Quartus GUI add it under
# Assignments > Settings > Timing Analyzer > SDC files.
create_clock -name CLOCK_50 -period 20.000 [get_ports {Clock}]
derive_clock_uncertainty
# Run (SW9) and Resetn (KEY0) are asynchronous push-button inputs; Run goes through sync2.
# No set_false_path / set_input_delay is applied, so I/O paths are reported as unconstrained;
# the Fmax and slack in results/quartus/ cover register-to-register paths only.
