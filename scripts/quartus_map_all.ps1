# Chạy Quartus Analysis & Synthesis (quartus_map) cho Lab 1–3, chép báo cáo vào results/quartus/.
# Dùng (PowerShell, từ gốc repo):  powershell -ExecutionPolicy Bypass -File scripts\quartus_map_all.ps1
# Cần Quartus Prime 18.1 Lite; sửa $qbin nếu cài ở chỗ khác. Project tạm đặt trong %TEMP%\p1_quartus.
$ErrorActionPreference = "Stop"
$repo = (Resolve-Path "$PSScriptRoot\..").Path -replace '\\','/'
$qbin = "C:\intelFPGA_lite\18.1\quartus\bin64"
$base = Join-Path $env:TEMP "p1_quartus"
$out  = Join-Path $repo "results/quartus"
New-Item -ItemType Directory -Force -Path $out | Out-Null

$L1 = "labs/lab1_accum_mult/rtl"; $L2 = "labs/lab2_fsm_morse/rtl"; $L3 = "labs/lab3_fpu8/rtl"
$jobs = @(
  @{ dir="lab1_accum8";         proj="accum8";            top="accum8";        sm=""; files=@("$L1/fa.sv","$L1/adder_n.sv","$L1/accum8.sv") },
  @{ dir="lab1_reg_mult8";      proj="reg_mult8";         top="reg_mult8";     sm=""; files=@("$L1/fa.sv","$L1/adder_n.sv","$L1/mult8.sv","$L1/reg_mult8.sv") },
  @{ dir="lab1_alu8";           proj="alu8";              top="alu8";          sm=""; files=@("$L1/fa.sv","$L1/adder_n.sv","$L1/mult8.sv","$L1/alu8.sv") },
  @{ dir="lab2_fsm_onehot";     proj="fsm_onehot";        top="fsm_onehot";    sm=""; files=@("$L2/dff_r.sv","$L2/fsm_onehot.sv") },
  @{ dir="lab2_fsm_onehot0";    proj="fsm_onehot0";       top="fsm_onehot0";   sm=""; files=@("$L2/dff_r.sv","$L2/fsm_onehot0.sv") },
  @{ dir="lab2_fsm_bin_user";   proj="fsm_binary_user";   top="fsm_binary";    sm="User-Encoded"; files=@("$L2/fsm_binary.sv") },
  @{ dir="lab2_fsm_bin_onehot"; proj="fsm_binary_onehot"; top="fsm_binary";    sm="One-Hot";      files=@("$L2/fsm_binary.sv") },
  @{ dir="lab2_seq_detect_sr";  proj="seq_detect_sr";     top="seq_detect_sr"; sm=""; files=@("$L2/shift_reg4.sv","$L2/seq_detect_sr.sv") },
  @{ dir="lab2_part4";          proj="part4";             top="part4";         sm=""; files=@("$L2/modulo_counter.sv","$L2/part4.sv") },
  @{ dir="lab3_fpu8";           proj="fpu8_addsub";       top="fpu8_addsub";   sm=""; files=@("$L3/fpu8_compare.sv","$L3/fpu8_align_addsub.sv","$L3/fpu8_normalize.sv","$L3/fpu8_addsub.sv") }
)

foreach ($j in $jobs) {
  $d = Join-Path $base $j.dir
  New-Item -ItemType Directory -Force -Path $d | Out-Null
  $tcl = @("project_new $($j.proj) -overwrite",
           "set_global_assignment -name FAMILY `"Cyclone V`"",
           "set_global_assignment -name DEVICE 5CSXFC6D6F31C6",
           "set_global_assignment -name TOP_LEVEL_ENTITY $($j.top)")
  foreach ($f in $j.files) { $tcl += "set_global_assignment -name SYSTEMVERILOG_FILE `"$repo/$f`"" }
  if ($j.sm -ne "") { $tcl += "set_global_assignment -name STATE_MACHINE_PROCESSING `"$($j.sm)`"" }
  $tcl += "project_close"
  ($tcl -join "`n") | Set-Content -Encoding ASCII (Join-Path $d "setup.tcl")
  Push-Location $d
  & "$qbin\quartus_sh.exe" -t setup.tcl | Out-Null
  & "$qbin\quartus_map.exe" $j.proj | Out-Null
  if ($LASTEXITCODE -ne 0) { Pop-Location; throw "quartus_map failed: $($j.proj)" }
  Copy-Item "$($j.proj).map.summary" (Join-Path $out "$($j.dir)__$($j.proj).map.summary")
  Copy-Item "$($j.proj).map.rpt"     (Join-Path $out "$($j.dir)__$($j.proj).map.rpt")
  Pop-Location
  Write-Host "OK: $($j.dir)"
}
Write-Host "Báo cáo ở results/quartus/. Mở RTL Viewer: mở $base\<dir>\<proj>.qpf trong Quartus, Tools > Netlist Viewers > RTL Viewer."
