# Haima cloud one-click bootstrap v2 (2026-12-20)
# No secrets in this file. Safe to re-run (idempotent). Does not bypass UAC.
# Fast verify only:   powershell -ExecutionPolicy Bypass -File bootstrap.ps1
# With installs:      powershell -ExecutionPolicy Bypass -File bootstrap.ps1 -InstallPython -InstallCodex -InstallGit
param(
  [switch]$InstallPython,
  [switch]$InstallCodex,
  [switch]$InstallGit,
  [switch]$InstallNode
)
$ErrorActionPreference = 'Continue'
$sw = [System.Diagnostics.Stopwatch]::StartNew()
$root = 'C:\muse-work'
foreach ($d in @($root,"$root\in","$root\out","$root\logs","$root\cache","$root\tools")) {
  if (-not (Test-Path $d)) { New-Item -ItemType Directory -Path $d -Force | Out-Null }
}
$stamp = Get-Date -Format yyyyMMdd-HHmmss
$log = "$root\logs\bootstrap-$stamp.log"
function Log($m){ $line="[$(Get-Date -Format HH:mm:ss)] $m"; Write-Host $line; Add-Content -Path $log -Value $line -Encoding UTF8 }
function Has($c){ return [bool](Get-Command $c -ErrorAction SilentlyContinue) }
function WingetInstall($id,$cmd){
  if (Has $cmd) { Log "OK present: $id"; return }
  if (-not (Has winget)) { Log "WARN winget missing, skip $id (manual install)"; return }
  Log "Installing $id via winget (may show UAC - user clicks Allow)..."
  winget install --id $id -e --silent --accept-package-agreements --accept-source-agreements 2>&1 | Tee-Object -Append $log
  # refresh PATH for this session
  $env:Path = [System.Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [System.Environment]::GetEnvironmentVariable('Path','User')
}

Log "== Haima bootstrap v2 start =="
Log "Host=$env:COMPUTERNAME User=$env:USERNAME"
try { $os=Get-CimInstance Win32_OperatingSystem; Log "OS=$($os.Caption) build=$($os.BuildNumber)" } catch {}
try { $cpu=Get-CimInstance Win32_Processor | Select-Object -First 1; Log "CPU=$($cpu.Name) cores=$($cpu.NumberOfCores) threads=$($cpu.NumberOfLogicalProcessors)" } catch {}
try { Log ("RAM_GB={0:N1}" -f ((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory/1GB)) } catch {}
Get-PSDrive -PSProvider FileSystem | ForEach-Object { Log ("Drive {0}: free={1:N1}GB used={2:N1}GB" -f $_.Name,($_.Free/1GB),($_.Used/1GB)) }

Log "== GPU =="
if (Has nvidia-smi) { nvidia-smi --query-gpu=name,memory.total,driver_version --format=csv 2>&1 | Tee-Object -Append $log }
else { Log "WARN nvidia-smi not found - check Task Manager > Performance > GPU, screenshot it" }

Log "== Power: no sleep on AC =="
powercfg /change standby-timeout-ac 0 | Out-Null
powercfg /change monitor-timeout-ac 0 | Out-Null

if ($InstallPython) { WingetInstall 'Python.Python.3.12' 'python' }
if ($InstallGit)    { WingetInstall 'Git.Git' 'git' }
if ($InstallNode -or $InstallCodex) { WingetInstall 'OpenJS.NodeJS.LTS' 'node' }

Log "== Python =="
if (Has python) {
  Log ("python: " + ((python --version 2>&1) -join ' '))
  if (-not (Test-Path "$root\venv\Scripts\python.exe")) {
    Log "Creating venv C:\muse-work\venv ..."
    python -m venv "$root\venv" 2>&1 | Tee-Object -Append $log
  } else { Log "OK venv exists" }
  if (Test-Path "$root\venv\Scripts\python.exe") {
    & "$root\venv\Scripts\python.exe" -m pip --version 2>&1 | Tee-Object -Append $log
    Log "Torch check (only if already installed; not auto-downloaded, large):"
    & "$root\venv\Scripts\python.exe" -c "import importlib.util;print('torch installed:', bool(importlib.util.find_spec('torch')))" 2>&1 | Tee-Object -Append $log
  }
} else { Log "WARN python missing - rerun with -InstallPython" }

Log "== Codex =="
if ($InstallCodex) {
  if (Has codex) { Log "OK codex present" }
  elseif (Has npm) { Log "Installing Codex CLI via npm..."; npm install -g @openai/codex 2>&1 | Tee-Object -Append $log }
  else { Log "WARN npm missing, cannot install Codex" }
}
if (Has codex) { Log ("codex: " + ((codex --version 2>&1) -join ' ')); Log "Use Astra: codex -m gpt-6-astra  (503 -> retry, fallback gpt-6.1-sol)" }
else { Log "codex not installed (rerun with -InstallCodex if needed this session)" }
Log "Codex config template: see codex-config.toml.template - copy to %USERPROFILE%\.codex\config.toml, key via env var only, never in files/chat."

Log "== Proxy / network quick check =="
Log "Yunjie (cloud proxy): user already installed 2026-12-20. Open it, log in manually, pick a node, then rerun this script."
foreach ($u in @('https://www.google.com','https://github.com','https://huggingface.co')) {
  try { $t=Measure-Command { Invoke-WebRequest -Uri $u -Method Head -TimeoutSec 10 -UseBasicParsing | Out-Null }; Log "NET OK $u $([int]$t.TotalMilliseconds)ms" }
  catch { Log "NET FAIL $u : $($_.Exception.Message)" }
}

Log "== Switches reminder (manual, cannot script) =="
Log "Muse app: Computer use ON + File system access ON. Then test: notepad typing, read C:\muse-work\in, write C:\muse-work\out\hello.txt"

$sw.Stop()
$report = [ordered]@{
  stamp=$stamp; host=$env:COMPUTERNAME; elapsed_sec=[int]$sw.Elapsed.TotalSeconds
  python=(Has python); codex=(Has codex); git=(Has git); node=(Has node); nvidia_smi=(Has nvidia-smi)
  root=$root; log=$log
}
$report | ConvertTo-Json | Set-Content -Path "$root\out\bootstrap-report-$stamp.json" -Encoding UTF8
Log "== Done in $([int]$sw.Elapsed.TotalSeconds)s. Log=$log Report=$root\out\bootstrap-report-$stamp.json =="
Log "Upload out\ + logs\ off-machine BEFORE shutdown (no persistent disk)."
