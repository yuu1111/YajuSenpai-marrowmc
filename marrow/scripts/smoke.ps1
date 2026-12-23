param(
    [Parameter(Mandatory)]
    [ValidateSet("assets", "ore-loop", "food", "provisions", "workstations", "stonecutter", "recipebook", "house-preview", "upstream-ports", "creative-tab")]
    [string]$Scenario,
    [Parameter(Mandatory)][string]$SetupRoot,
    [Parameter(Mandatory)][string]$Pack,
    [Parameter(Mandatory)][string]$Prism,
    [Parameter(Mandatory)][string]$Java,
    [Parameter(Mandatory)][string]$OutputDir,
    [string]$SdkRoot,
    [string]$MarrowExe,
    [string]$RuntimeDll,
    [string]$AgentJar,
    [string]$Mvmap
)

$ErrorActionPreference = "Stop"
$SetupRoot = (Resolve-Path -LiteralPath $SetupRoot).Path
$Pack = (Resolve-Path -LiteralPath $Pack).Path
$OutputDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputDir)
$fixtures = Join-Path (Split-Path -Parent $PSScriptRoot) "tests/smoke"
$scenarioPath = Join-Path $fixtures "$Scenario.json"
$markers = Get-Content -LiteralPath (Join-Path $fixtures "markers.json") -Raw | ConvertFrom-Json -AsHashtable
$required = $markers[$Scenario]
$world = (Get-Content -LiteralPath $scenarioPath -Raw | ConvertFrom-Json).world.name
$tempRoot = Join-Path $env:TEMP "opencode"
$filter = "marrow-e2e-1.21.1-*"
$before = @(Get-ChildItem -LiteralPath $tempRoot -Directory -Filter $filter -ErrorAction SilentlyContinue | ForEach-Object FullName)

$sdk = if ($SdkRoot) { (Resolve-Path -LiteralPath $SdkRoot).Path } else { Join-Path $SetupRoot "marrow-src" }
$marrow = if ($MarrowExe) { (Resolve-Path -LiteralPath $MarrowExe).Path } else { Join-Path $SetupRoot "bin/marrow.exe" }
$optional = @()
if ($RuntimeDll) { $optional += @("--dll", (Resolve-Path -LiteralPath $RuntimeDll).Path) }
if ($AgentJar) { $optional += @("--agent-jar", (Resolve-Path -LiteralPath $AgentJar).Path) }
if ($Mvmap) { $optional += @("--mvmap", (Resolve-Path -LiteralPath $Mvmap).Path) }
Push-Location -LiteralPath $sdk
try {
    & $marrow mc-driver --mc 1.21.1 --scenario $scenarioPath `
        --prism $Prism --java $Java --clot $Pack --headless --require-runtime --keep-gamedir --out-dir $OutputDir --json @optional
    if ($LASTEXITCODE -ne 0) { throw "Minecraft smoke exited with $LASTEXITCODE" }
} finally {
    Pop-Location
}

if ($required.Count -eq 0) { return }
$worlds = @(Get-ChildItem -LiteralPath $tempRoot -Directory -Filter $filter | Where-Object {
    $_.FullName -notin $before -and (Test-Path -LiteralPath (Join-Path $_.FullName "saves/$world"))
})
if ($worlds.Count -ne 1) { throw "Could not identify the disposable test world: $world" }
$log = Join-Path $worlds[0].FullName "logs/latest.log"
$prefix = [regex]::Escape("[Server thread/INFO]:") + ".*" + [regex]::Escape("[Server] YJPASS_")
$actual = @(Select-String -LiteralPath $log -Pattern ($prefix + "([a-z0-9_]+)$") |
    ForEach-Object { $_.Matches[0].Groups[1].Value })
$missing = @($required | Where-Object { $_ -cnotin $actual })
if ($missing.Count -gt 0) { throw "Missing gameplay results: $($missing -join ", ") ($log)" }
Write-Output "Verified $($required.Count) gameplay results ($log)"
