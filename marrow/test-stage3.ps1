param(
    [Parameter(Mandatory)][string]$SetupRoot,
    [Parameter(Mandatory)][string]$Pack,
    [Parameter(Mandatory)][string]$Prism,
    [Parameter(Mandatory)][string]$Java,
    [Parameter(Mandatory)][string]$OutputDir,
    [switch]$Provisions,
    [switch]$Workstations,
    [switch]$Stonecutter,
    [switch]$HousePreview,
    [switch]$RecipeBook
)

$ErrorActionPreference = "Stop"
if (@($Provisions, $Workstations, $Stonecutter, $HousePreview, $RecipeBook).Where({ $_ }).Count -gt 1) { throw "Select one smoke scenario" }
$SetupRoot = (Resolve-Path -LiteralPath $SetupRoot).Path
$Pack = (Resolve-Path -LiteralPath $Pack).Path
$OutputDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputDir)
$scenario, $world = if ($RecipeBook) {
    "recipebook-smoke.json", "yajusenpai_recipebook"
} elseif ($HousePreview) {
    "house-preview-smoke.json", "yajusenpai_house_preview"
} elseif ($Stonecutter) {
    "stonecutter-smoke.json", "yajusenpai_stonecutter"
} elseif ($Workstations) {
    "workstations-smoke.json", "yajusenpai_workstations"
} elseif ($Provisions) {
    "provisions-smoke.json", "yajusenpai_provisions"
} else {
    "stage3-smoke.json", "yajusenpai_stage3"
}
$tmp = Join-Path $env:TEMP "opencode"
$filter = "marrow-e2e-1.21.1-*"
$before = @(Get-ChildItem -LiteralPath $tmp -Directory -Filter $filter -ErrorAction SilentlyContinue | ForEach-Object FullName)
Push-Location -LiteralPath (Join-Path $SetupRoot "marrow-src")
try {
    & (Join-Path $SetupRoot "bin/marrow.exe") mc-driver --mc 1.21.1 --scenario (Join-Path $PSScriptRoot $scenario) `
        --prism $Prism --java $Java --clot $Pack --require-runtime --keep-gamedir --out-dir $OutputDir --json
    if ($LASTEXITCODE -ne 0) { throw "Minecraft smoke exited with $LASTEXITCODE" }
} finally {
    Pop-Location
}
$worlds = @(Get-ChildItem -LiteralPath $tmp -Directory -Filter $filter | Where-Object {
    $_.FullName -notin $before -and (Test-Path -LiteralPath (Join-Path $_.FullName "saves/$world"))
})
if ($worlds.Count -ne 1) { throw "Could not identify disposable test world" }
$log = Join-Path $worlds[0].FullName "logs/latest.log"
$required = if ($RecipeBook) {
    @("book_initial", "book_tools", "book_tea", "book_has_recipes",
        "ore_direct_0", "ore_direct_1", "ore_direct_2", "ore_direct_3", "beacon_base", "beacon_payment", "cluster_tag")
} elseif ($HousePreview) {
    @("house_empty", "house_placed", "house_safe", "house_door", "house_dirt", "house_loot")
} elseif ($Stonecutter) {
    @("stonecut_output", "stonecut_input", "face_placed", "face_drop")
} elseif ($Workstations) {
    @("smoked", "yjnium_furnace", "yjnium_blast", "yajusenpai_furnace", "yajusenpai_blast")
} elseif ($Provisions) {
    @("apple_crafted", "potato_crafted", "extended_crafted", "extended_consumed", "extended_effect",
        "extended_slowness", "strong_crafted", "strong_consumed", "strong_effect", "strong_slowness")
} else {
    @("tea_crafted", "tea_in_hand", "tea_full_start", "tea_consumed", "tea_effect", "potato_baked", "medikara_placed")
}
foreach ($marker in $required) {
    $pattern = [regex]::Escape("[Server thread/INFO]:") + ".*" + [regex]::Escape("[Server] YJPASS_$marker") + "$"
    if (-not (Select-String -LiteralPath $log -Pattern $pattern -Quiet)) {
        throw "Missing gameplay result: $marker ($log)"
    }
}
Write-Output "Verified $($required.Count) gameplay results ($log)"
