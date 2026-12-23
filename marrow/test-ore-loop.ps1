param(
    [Parameter(Mandatory)][string]$SetupRoot,
    [Parameter(Mandatory)][string]$Pack,
    [Parameter(Mandatory)][string]$Prism,
    [Parameter(Mandatory)][string]$Java,
    [Parameter(Mandatory)][string]$OutputDir
)

$ErrorActionPreference = "Stop"
$SetupRoot = (Resolve-Path -LiteralPath $SetupRoot).Path
$Pack = (Resolve-Path -LiteralPath $Pack).Path
$OutputDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputDir)
$tmp = Join-Path $env:TEMP "opencode"
$filter = "marrow-e2e-1.21.1-*"
$before = @(Get-ChildItem -LiteralPath $tmp -Directory -Filter $filter -ErrorAction SilentlyContinue | ForEach-Object FullName)
Push-Location -LiteralPath (Join-Path $SetupRoot "marrow-src")
try {
    & (Join-Path $SetupRoot "bin/marrow.exe") mc-driver --mc 1.21.1 --scenario (Join-Path $PSScriptRoot "ore-loop-smoke.json") `
        --prism $Prism --java $Java --clot $Pack --require-runtime --keep-gamedir --out-dir $OutputDir --json
    if ($LASTEXITCODE -ne 0) { throw "Minecraft smoke exited with $LASTEXITCODE" }
} finally {
    Pop-Location
}
$worlds = @(Get-ChildItem -LiteralPath $tmp -Directory -Filter $filter | Where-Object {
    $_.FullName -notin $before -and (Test-Path -LiteralPath (Join-Path $_.FullName "saves/yajusenpai_ore_loop"))
})
if ($worlds.Count -ne 1) { throw "Could not identify disposable test world" }
$log = Join-Path $worlds[0].FullName "logs/latest.log"
$required = @("yjnium_raw_hotbar", "yjnium_smelt", "yjnium_craft",
    "yajusenpai_raw_hotbar", "yajusenpai_smelt", "yajusenpai_craft", "mined_block", "mined_drop",
    "pack_raw", "unpack_raw", "pack_ingot", "unpack_ingot", "unpack_nugget", "pack_nugget", "sword",
    "axe_crafted", "axe_used", "armor_crafted", "armor_in_hand", "armor_slot", "armor_stat", "planks_crafted", "log_axis", "planks_placed")
foreach ($marker in $required) {
    $pattern = [regex]::Escape("[Server thread/INFO]:") + ".*" + [regex]::Escape("[Server] YJPASS_$marker") + "$"
    if (-not (Select-String -LiteralPath $log -Pattern $pattern -Quiet)) {
        throw "Missing gameplay result: $marker ($log)"
    }
}
Write-Output "Verified $($required.Count) gameplay results ($log)"
