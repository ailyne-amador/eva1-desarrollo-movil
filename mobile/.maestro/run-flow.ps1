[CmdletBinding()]
param(
  [Parameter(Mandatory, Position = 0)]
  [string]$Flow,
  [switch]$SkipDbReset
)

$ErrorActionPreference = 'Stop'
$flowPath = Join-Path $PSScriptRoot $Flow
if (-not (Test-Path -LiteralPath $flowPath -PathType Leaf)) {
  throw "Maestro flow not found: $flowPath"
}

if (-not $SkipDbReset) {
  $repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
  & (Join-Path $repoRoot 'server\reset-test-db.ps1')
}

$artifactPath = Join-Path $PSScriptRoot 'artifacts'
New-Item -ItemType Directory -Force -Path $artifactPath | Out-Null
$runId = Get-Date -Format 'yyyyMMdd-HHmmss-fff'
$name = [System.IO.Path]::GetFileNameWithoutExtension($Flow)
$maestroLog = Join-Path $artifactPath "$name-$runId.log"

& maestro test $flowPath 2>&1 | Tee-Object -FilePath $maestroLog
$exitCode = $LASTEXITCODE
if ($exitCode -eq 0) {
  exit 0
}

try {
  $remoteScreenshot = "/sdcard/maestro-failure-$runId.png"
  $screenshot = Join-Path $artifactPath "$name-$runId.png"
  & adb shell screencap -p $remoteScreenshot
  if ($LASTEXITCODE -eq 0) {
    & adb pull $remoteScreenshot $screenshot | Out-Null
    if ($LASTEXITCODE -ne 0) {
      Write-Warning "Could not pull the failure screenshot."
    }
  } else {
    Write-Warning "Could not capture the failure screenshot."
  }
} catch {
  Write-Warning "Could not capture the failure screenshot: $_"
}

try {
  $logcat = Join-Path $artifactPath "$name-$runId-logcat.txt"
  & adb logcat -d -t 2000 | Set-Content -LiteralPath $logcat
  if ($LASTEXITCODE -ne 0) {
    Write-Warning "Could not save adb logcat."
  }
} catch {
  Write-Warning "Could not save adb logcat: $_"
}

exit $exitCode
