param(
    [Parameter(Mandatory)][string]$SetupRoot,
    [Parameter(Mandatory)][string]$Output,
    [string]$BloodRoot
)

$ErrorActionPreference = "Stop"
$SetupRoot = (Resolve-Path -LiteralPath $SetupRoot).Path
$Output = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Output)
$source = Split-Path -Parent $PSScriptRoot
$repo = Split-Path -Parent $source
$marrow = Join-Path $SetupRoot "build/windows-dev/bin/marrow.exe"
$blood = if ($BloodRoot) { (Resolve-Path -LiteralPath $BloodRoot).Path } else { Join-Path $SetupRoot ".toolchain/blood-win" }
foreach ($path in @($marrow, (Join-Path $blood "bin/blood.exe"), (Join-Path $blood "share/blood/std-store"))) {
    if (-not (Test-Path -LiteralPath $path)) { throw "Missing Marrow 0.3.3 development artifact: $path" }
}
$env:Path = "$(Join-Path $blood "bin");$env:Path"
$env:BLOOD_STD_STORE = Join-Path $blood "share/blood/std-store"
$stage = Join-Path ([IO.Path]::GetTempPath()) ("yajusenpai-marrow-" + [guid]::NewGuid().ToString("N"))
$mod = Join-Path $stage "yajusenpai"
if (Test-Path -LiteralPath $Output) { throw "Output already exists: $Output" }
New-Item -ItemType Directory -Path $stage | Out-Null
try {
    New-Item -ItemType Directory -Path $mod | Out-Null
    foreach ($entry in @("marrow.blood", "package.blood", "assets", "data")) {
        Copy-Item -LiteralPath (Join-Path $source $entry) -Destination $mod -Recurse
    }
    Get-ChildItem -LiteralPath $source -File -Filter "*.blood" |
        Where-Object Name -NotIn "marrow.blood", "package.blood" |
        Copy-Item -Destination $mod
    Copy-Item -LiteralPath (Join-Path $source "lib/yaju_support") -Destination (Join-Path $stage "yaju_support") -Recurse
    $vanillaAssets = Join-Path $mod "assets/yajusenpai"
    $originalAssets = Join-Path $repo "common/src/main/resources/assets/yajusenpai"
    foreach ($model in Get-ChildItem -LiteralPath (Join-Path $vanillaAssets "models") -File -Filter "*.json" -Recurse) {
        $definition = Get-Content -LiteralPath $model.FullName -Raw | ConvertFrom-Json
        if (-not $definition.textures) { continue }
        foreach ($texture in $definition.textures.PSObject.Properties.Value) {
            if ($texture -notmatch "^yajusenpai:([a-z0-9_/-]+)$") { continue }
            $relative = "textures/$($Matches[1]).png"
            $destination = Join-Path $vanillaAssets $relative
            New-Item -ItemType Directory -Path (Split-Path -Parent $destination) -Force | Out-Null
            $source = Join-Path $originalAssets $relative
            Copy-Item -LiteralPath $source -Destination $destination
            if (Test-Path -LiteralPath "$source.mcmeta") {
                Copy-Item -LiteralPath "$source.mcmeta" -Destination "$destination.mcmeta"
            }
        }
    }
    $sound = "sounds/medikara/all.ogg"
    $soundDestination = Join-Path $vanillaAssets $sound
    New-Item -ItemType Directory -Path (Split-Path -Parent $soundDestination) -Force | Out-Null
    Copy-Item -LiteralPath (Join-Path $originalAssets $sound) -Destination $soundDestination
    Push-Location -LiteralPath $SetupRoot
    try {
        & $marrow fuse --compile $stage -o $Output --mc 26.4.1 --sdk $SetupRoot --db (Join-Path $stage "blood-db") `
            --lock (Join-Path $stage "marrow.lock") --dispatch (Join-Path $stage "generated_dispatch.blood") --json
        if ($LASTEXITCODE -ne 0) { throw "marrow fuse exited with $LASTEXITCODE" }
    } finally {
        Pop-Location
    }
} finally {
    if (Test-Path -LiteralPath $stage) {
        $resolved = (Resolve-Path -LiteralPath $stage).Path
        if ($resolved -ne $stage) { throw "Unexpected staging directory: $resolved" }
        Remove-Item -LiteralPath $resolved -Recurse -Force
    }
}
