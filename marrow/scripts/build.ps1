param(
    [Parameter(Mandatory)][string]$SetupRoot,
    [Parameter(Mandatory)][string]$Output,
    [string]$SdkRoot,
    [string]$MarrowExe,
    [switch]$WithPrismMods
)

$ErrorActionPreference = "Stop"
$SetupRoot = (Resolve-Path -LiteralPath $SetupRoot).Path
$Output = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Output)
$source = Split-Path -Parent $PSScriptRoot
$repo = Split-Path -Parent $source
$sdk = if ($SdkRoot) { (Resolve-Path -LiteralPath $SdkRoot).Path } else { Join-Path $SetupRoot "marrow-src" }
$marrow = if ($MarrowExe) { (Resolve-Path -LiteralPath $MarrowExe).Path } else { Join-Path $SetupRoot "bin/marrow.exe" }
$env:Path = "$(Join-Path $SetupRoot "bin");$env:Path"
$env:BLOOD_STD_STORE = Join-Path $SetupRoot "blood-std-store"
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
    if ($WithPrismMods) {
        $ids = @("vessel", "jei", "bloodstream", "ferrite", "dynamicfps", "badopt", "c2me",
            "perf_terrain", "perf_batch", "hudcache", "entitycull", "perf_startup", "perf_sim",
            "enderio", "laserio", "mekanism", "refinedstorage")
        foreach ($id in $ids) {
            Copy-Item -LiteralPath (Join-Path $sdk "mods/$id") -Destination (Join-Path $stage $id) -Recurse
        }
    }
    Push-Location -LiteralPath $sdk
    try {
        & $marrow fuse --compile $stage -o $Output --mc 1.21.1 --sdk $sdk `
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
