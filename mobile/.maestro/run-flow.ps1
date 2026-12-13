[CmdletBinding()]
param(
  [Parameter(Mandatory, Position = 0)]
  [string]$Flow,
  [switch]$SkipDbReset,
  [string]$JUnitReportPath,
  [string]$ScreenshotPath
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

$maestroArgs = @('test')
if ($JUnitReportPath) {
  $reportPath = [System.IO.Path]::GetFullPath($JUnitReportPath)
  $reportDirectory = Split-Path -Parent $reportPath
  if ($reportDirectory) {
    New-Item -ItemType Directory -Force -Path $reportDirectory | Out-Null
  }
  $maestroArgs += '--format=JUNIT'
  $maestroArgs += "--output=$reportPath"
}
$maestroArgs += $flowPath
& maestro @maestroArgs 2>&1 | Tee-Object -FilePath $maestroLog
$exitCode = $LASTEXITCODE
if ($exitCode -eq 0) {
  if ($ScreenshotPath) {
    $localScreenshot = [System.IO.Path]::GetFullPath($ScreenshotPath)
    $screenshotDirectory = Split-Path -Parent $localScreenshot
    if ($screenshotDirectory) {
      New-Item -ItemType Directory -Force -Path $screenshotDirectory | Out-Null
    }
    $remoteScreenshot = "/sdcard/maestro-success-$runId.png"
    & adb shell screencap -p $remoteScreenshot
    if ($LASTEXITCODE -eq 0) {
      & adb pull $remoteScreenshot $localScreenshot | Out-Null
      if ($LASTEXITCODE -ne 0) {
        Write-Warning "Could not pull the success screenshot."
      }
    } else {
      Write-Warning "Could not capture the success screenshot."
    }
  }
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
