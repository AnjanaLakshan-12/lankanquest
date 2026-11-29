param([string]$Device = 'emulator-5554', [switch]$Diagnostic)
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$configPath = Join-Path $projectRoot 'config/payhere.sandbox.local.json'
if (-not (Test-Path -LiteralPath $configPath)) {
  throw 'Copy config/payhere.sandbox.example.json to config/payhere.sandbox.local.json and enter your sandbox credentials locally.'
}
Push-Location $projectRoot
try {
  $entryPoint = if ($Diagnostic) { 'tool/payhere_sandbox_probe.dart' } else { 'lib/main.dart' }
  & flutter run -d $Device -t $entryPoint "--dart-define-from-file=$configPath"
  if ($LASTEXITCODE -ne 0) { throw 'Flutter sandbox launch failed.' }
} finally { Pop-Location }
