# Runs Quartus Analysis & Synthesis (quartus_map) for Labs 1–6 (plus Fit + 50 MHz STA for Labs 5–6)
# and copies the reports to results/quartus/.
# Usage (PowerShell, from the repository root):  powershell -ExecutionPolicy Bypass -File scripts\quartus_map_all.ps1
# Requires Quartus Prime 18.1 Lite; edit $qbin if it is installed elsewhere. Temporary projects go to %TEMP%\p1_quartus.
$ErrorActionPreference = "Stop"
$repo = (Resolve-Path "$PSScriptRoot\..").Path -replace '\\','/'
$qbin = "C:\intelFPGA_lite\18.1\quartus\bin64"
$base = Join-Path $env:TEMP "p1_quartus"
$out  = Join-Path $repo "results/quartus"
New-Item -ItemType Directory -Force -Path $out | Out-Null

$L1 = "labs/lab1_accum_mult/rtl"; $L2 = "labs/lab2_fsm_morse/rtl"; $L3 = "labs/lab3_fpu8/rtl"
$L4 = "labs/lab4_cpu_v1/rtl";    $L5 = "labs/lab5_cpu_v2/rtl";    $L6 = "labs/lab6_cpu_v3/rtl"

$jobs = @(
  @{ dir="lab1_accum8";         proj="accum8";            top="accum8";        sm="";             sdc=""; sta=$false; files=@("$L1/fa.sv","$L1/adder_n.sv","$L1/accum8.sv") },
  @{ dir="lab1_reg_mult8";      proj="reg_mult8";         top="reg_mult8";     sm="";             sdc=""; sta=$false; files=@("$L1/fa.sv","$L1/adder_n.sv","$L1/mult8.sv","$L1/reg_mult8.sv") },
  @{ dir="lab1_alu8";           proj="alu8";              top="alu8";          sm="";             sdc=""; sta=$false; files=@("$L1/fa.sv","$L1/adder_n.sv","$L1/mult8.sv","$L1/alu8.sv") },
  @{ dir="lab2_fsm_onehot";     proj="fsm_onehot";        top="fsm_onehot";    sm="";             sdc=""; sta=$false; files=@("$L2/dff_r.sv","$L2/fsm_onehot.sv") },
  @{ dir="lab2_fsm_onehot0";    proj="fsm_onehot0";       top="fsm_onehot0";   sm="";             sdc=""; sta=$false; files=@("$L2/dff_r.sv","$L2/fsm_onehot0.sv") },
  @{ dir="lab2_fsm_bin_user";   proj="fsm_binary_user";   top="fsm_binary";    sm="User-Encoded"; sdc=""; sta=$false; files=@("$L2/fsm_binary.sv") },
  @{ dir="lab2_fsm_bin_onehot"; proj="fsm_binary_onehot"; top="fsm_binary";    sm="One-Hot";      sdc=""; sta=$false; files=@("$L2/fsm_binary.sv") },
  @{ dir="lab2_seq_detect_sr";  proj="seq_detect_sr";     top="seq_detect_sr"; sm="";             sdc=""; sta=$false; files=@("$L2/shift_reg4.sv","$L2/seq_detect_sr.sv") },
  @{ dir="lab2_part4";          proj="part4";             top="part4";         sm="";             sdc=""; sta=$false; files=@("$L2/modulo_counter.sv","$L2/part4.sv") },
  @{ dir="lab3_fpu8";           proj="fpu8_addsub";       top="fpu8_addsub";   sm="";             sdc=""; sta=$false; files=@("$L3/fpu8_compare.sv","$L3/fpu8_align_addsub.sv","$L3/fpu8_normalize.sv","$L3/fpu8_addsub.sv") },
  @{ dir="lab4_proc";           proj="proc";              top="proc";          sm="";             sdc=""; sta=$false; files=@("$L4/dec3to8.sv","$L4/regn.sv","$L4/addsub9.sv","$L4/proc.sv") },
  @{ dir="lab4_top_e2";         proj="top_e2";            top="top_e2";        sm="";             sdc=""; sta=$false; files=@("$L4/dec3to8.sv","$L4/regn.sv","$L4/addsub9.sv","$L4/proc.sv","$L4/counter5.sv","$L4/rom32x9.sv","$L4/top_e2.sv") },
  @{ dir="lab5_top_sys";        proj="top_sys_v2";        top="top_sys";       sm="";             sdc="constraints/top_sys_50mhz.sdc"; sta=$true; files=@("$L5/dec3to8.sv","$L5/regn.sv","$L5/addsub9.sv","$L5/pc_count.sv","$L5/proc.sv","$L5/sync2.sv","$L5/ram128x9.sv","$L5/top_sys.sv") },
  @{ dir="lab6_fpu9";           proj="fpu9_addsub";       top="fpu9_addsub";   sm="";             sdc=""; sta=$false; files=@("$L6/fpu9_compare.sv","$L6/fpu9_align_addsub.sv","$L6/fpu9_normalize.sv","$L6/fpu9_addsub.sv") },
  @{ dir="lab6_top_sys";        proj="top_sys_v3";        top="top_sys";       sm="";             sdc="constraints/top_sys_50mhz.sdc"; sta=$true; files=@("$L6/dec3to8.sv","$L6/regn.sv","$L6/addsub9.sv","$L6/pc_count.sv","$L6/fpu9_compare.sv","$L6/fpu9_align_addsub.sv","$L6/fpu9_normalize.sv","$L6/fpu9_addsub.sv","$L6/proc.sv","$L6/sync2.sv","$L6/ram128x9.sv","$L6/top_sys.sv") }
)

foreach ($j in $jobs) {
  $d = Join-Path $base $j.dir
  New-Item -ItemType Directory -Force -Path $d | Out-Null
  foreach ($mem in @("labs/lab4_cpu_v1/mem/prog_e2.hex","labs/lab5_cpu_v2/mem/led_count.hex","labs/lab6_cpu_v3/mem/addf_demo.hex")) {
    $dst = Join-Path $d (Split-Path $mem -Parent)
    New-Item -ItemType Directory -Force -Path $dst | Out-Null
    Copy-Item "$repo/$mem" $dst -Force
  }
  $tcl = @("project_new $($j.proj) -overwrite",
           "set_global_assignment -name FAMILY `"Cyclone V`"",
           "set_global_assignment -name DEVICE 5CSXFC6D6F31C6",
           "set_global_assignment -name TOP_LEVEL_ENTITY $($j.top)")
  foreach ($f in $j.files) { $tcl += "set_global_assignment -name SYSTEMVERILOG_FILE `"$repo/$f`"" }
  if ($j.sm  -ne "") { $tcl += "set_global_assignment -name STATE_MACHINE_PROCESSING `"$($j.sm)`"" }
  if ($j.sdc -ne "") { $tcl += "set_global_assignment -name SDC_FILE `"$repo/$($j.sdc)`"" }
  $tcl += "project_close"
  ($tcl -join "`n") | Set-Content -Encoding ASCII (Join-Path $d "setup.tcl")
  Push-Location $d
  & "$qbin\quartus_sh.exe" -t setup.tcl | Out-Null
  & "$qbin\quartus_map.exe" $j.proj | Out-Null
  if ($LASTEXITCODE -ne 0) { Pop-Location; throw "quartus_map failed: $($j.proj)" }
  Copy-Item "$($j.proj).map.summary" (Join-Path $out "$($j.dir)__$($j.proj).map.summary") -Force
  Copy-Item "$($j.proj).map.rpt"     (Join-Path $out "$($j.dir)__$($j.proj).map.rpt") -Force
  if ($j.sta) {
    & "$qbin\quartus_fit.exe" $j.proj | Out-Null
    if ($LASTEXITCODE -ne 0) { Pop-Location; throw "quartus_fit failed: $($j.proj)" }
    & "$qbin\quartus_sta.exe" $j.proj | Out-Null
    if ($LASTEXITCODE -ne 0) { Pop-Location; throw "quartus_sta failed: $($j.proj)" }
    Copy-Item "$($j.proj).sta.summary" (Join-Path $out "$($j.dir)__$($j.proj).sta.summary") -Force
    Copy-Item "$($j.proj).sta.rpt"     (Join-Path $out "$($j.dir)__$($j.proj).sta.rpt") -Force
    if ($j.dir -eq "lab6_top_sys") {
      $outFwd = ($out -replace '\\','/')
      $staTcl = "project_open $($j.proj)`ncreate_timing_netlist`nread_sdc`nupdate_timing_netlist`nreport_timing -setup -npaths 3 -detail full_path -panel_name {Setup} -file `"$outFwd/$($j.dir)__critical_path.txt`"`nproject_close"
      $staTcl | Set-Content -Encoding ASCII (Join-Path $d "sta_path.tcl")
      & "$qbin\quartus_sta.exe" -t sta_path.tcl | Out-Null
    }
  }
  Pop-Location
  Write-Host "OK: $($j.dir)"
}
Write-Host "Reports are in results/quartus/. RTL Viewer: open $base\<dir>\<proj>.qpf in Quartus, Tools > Netlist Viewers > RTL Viewer."
