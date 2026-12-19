# Haima cloud bootstrap - idempotent, no secrets, safe to re-run.
# Run in PowerShell: powershell -ExecutionPolicy Bypass -File install.ps1
$ErrorActionPreference = 'Continue'
$root = 'C:\muse-work'
foreach ($d in @($root, "$root\in", "$root\out", "$root\logs", "$root\cache")) {
  if (-not (Test-Path $d)) { New-Item -ItemType Directory -Path $d | Out-Null }
}
$log = "$root\logs\bootstrap-$(Get-Date -Format yyyyMMdd-HHmmss).log"
function Log($m) { $line = "[$(Get-Date -Format HH:mm:ss)] $m"; Write-Host $line; Add-Content $log $line }

Log "== Machine =="
Log "Host: $env:COMPUTERNAME  User: $env:USERNAME"
Get-CimInstance Win32_OperatingSystem | ForEach-Object { Log "OS: $($_.Caption) build $($_.BuildNumber)" }
Get-CimInstance Win32_Processor | ForEach-Object { Log "CPU: $($_.Name) cores=$($_.NumberOfCores) threads=$($_.NumberOfLogicalProcessors)" }
Log ("RAM GB: {0:N1}" -f ((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB))
Get-PSDrive -PSProvider FileSystem | ForEach-Object { Log ("Drive {0}: free {1:N1} GB / used {2:N1} GB" -f $_.Name, ($_.Free/1GB), ($_.Used/1GB)) }

Log "== GPU =="
if (Get-Command nvidia-smi -ErrorAction SilentlyContinue) { nvidia-smi | Tee-Object -Append $log }
else { Log "nvidia-smi not found - check driver / Task Manager GPU tab" }

Log "== Power: never sleep on AC =="
powercfg /change standby-timeout-ac 0 | Out-Null
powercfg /change monitor-timeout-ac 0 | Out-Null

Log "== Packages (winget, skip if present) =="
$pkgs = @(
  @{Id='Python.Python.3.12'; Cmd='python'},
  @{Id='Git.Git'; Cmd='git'},
  @{Id='OpenJS.NodeJS.LTS'; Cmd='node'},
  @{Id='7zip.7zip'; Cmd='7z'},
  @{Id='Google.Chrome'; Cmd='chrome'},
  @{Id='Microsoft.VisualStudioCode'; Cmd='code'}
)
foreach ($p in $pkgs) {
  if (Get-Command $p.Cmd -ErrorAction SilentlyContinue) { Log "OK present: $($p.Id)" }
  elseif (Get-Command winget -ErrorAction SilentlyContinue) {
    Log "Installing $($p.Id) ..."
    winget install --id $p.Id -e --silent --accept-package-agreements --accept-source-agreements 2>&1 | Tee-Object -Append $log
  } else { Log "winget missing, cannot install $($p.Id)" }
}

Log "== Versions =="
foreach ($c in @('python --version','git --version','node --version')) {
  try { Log "$c => $(Invoke-Expression $c 2>&1)" } catch { Log "$c failed" }
}
Log "Done. Log: $log"
Log "Next: Xiaomo pulls task pack into $root\in, outputs go to $root\out, upload out/ before shutdown."
