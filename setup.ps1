# setup.ps1 - PhotoGuard installer (English only to avoid encoding issues)

$ErrorActionPreference = "Stop"

# 1. Find Python
Write-Host "[1/4] Checking Python..." -ForegroundColor Cyan
$pythonw = Get-Command pythonw.exe -ErrorAction SilentlyContinue
if (-not $pythonw) {
    Write-Host "Python not found. Please install from https://python.org" -ForegroundColor Red
    exit 1
}
$pythonwPath = $pythonw.Source
$pipPath = Join-Path (Split-Path $pythonwPath) "Scripts\pip.exe"
Write-Host "  Python: $pythonwPath" -ForegroundColor Green

# 2. Install opencv-python
Write-Host "[2/4] Installing opencv-python..." -ForegroundColor Cyan
& $pipPath install opencv-python --quiet
Write-Host "  Done." -ForegroundColor Green

# 3. Copy script
Write-Host "[3/4] Copying script..." -ForegroundColor Cyan
$destDir = Join-Path $env:USERPROFILE "AppData\Local\PhotoGuard"
$destScript = Join-Path $destDir "photo_guard.py"
New-Item -ItemType Directory -Force -Path $destDir | Out-Null

$scriptSrc = Join-Path $PSScriptRoot "photo_guard.py"
if (-not (Test-Path $scriptSrc)) {
    Write-Host "Cannot find photo_guard.py. Make sure it is in the same folder as setup.ps1" -ForegroundColor Red
    exit 1
}
Copy-Item $scriptSrc $destScript -Force
Write-Host "  Copied to: $destScript" -ForegroundColor Green

# 4. Register scheduled task
Write-Host "[4/4] Creating scheduled task..." -ForegroundColor Cyan
$taskName = "PhotoGuard_UnlockCapture"

$xmlTask = @"
<?xml version="1.0" encoding="UTF-16"?>
<Task version="1.2" xmlns="http://schemas.microsoft.com/windows/2004/02/mit/task">
  <RegistrationInfo><Description>Take photo on screen unlock</Description></RegistrationInfo>
  <Triggers>
    <SessionStateChangeTrigger>
      <Enabled>true</Enabled>
      <StateChange>SessionUnlock</StateChange>
      <UserId>$env:USERDOMAIN\$env:USERNAME</UserId>
    </SessionStateChangeTrigger>
    <LogonTrigger>
      <Enabled>true</Enabled>
      <UserId>$env:USERDOMAIN\$env:USERNAME</UserId>
    </LogonTrigger>
  </Triggers>
  <Principals>
    <Principal id="Author">
      <UserId>$env:USERDOMAIN\$env:USERNAME</UserId>
      <LogonType>InteractiveToken</LogonType>
      <RunLevel>LeastPrivilege</RunLevel>
    </Principal>
  </Principals>
  <Settings>
    <MultipleInstancesPolicy>IgnoreNew</MultipleInstancesPolicy>
    <DisallowStartIfOnBatteries>false</DisallowStartIfOnBatteries>
    <StopIfGoingOnBatteries>false</StopIfGoingOnBatteries>
    <ExecutionTimeLimit>PT2M</ExecutionTimeLimit>
    <Priority>7</Priority>
  </Settings>
  <Actions Context="Author">
    <Exec>
      <Command>$pythonwPath</Command>
      <Arguments>"$destScript"</Arguments>
    </Exec>
  </Actions>
</Task>
"@

Unregister-ScheduledTask -TaskName $taskName -Confirm:$false -ErrorAction SilentlyContinue
Register-ScheduledTask -TaskName $taskName -Xml $xmlTask -Force | Out-Null
Write-Host "  Task created: $taskName" -ForegroundColor Green

Write-Host ""
Write-Host "Install complete!" -ForegroundColor Yellow
Write-Host "Photos will be saved to: D:\GuardPhotos\" -ForegroundColor Yellow
Write-Host "Trigger: every screen unlock / login" -ForegroundColor Yellow
