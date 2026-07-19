$ErrorActionPreference = 'Stop'

$project = Split-Path -Parent $PSScriptRoot
$sourceRoots = @(
    Join-Path $PSScriptRoot 'teb_assets_full'
    Join-Path $PSScriptRoot 'cecil_assets_full'
)
$locRoots = @(
    Join-Path $PSScriptRoot 'teb_inventory\text'
    Join-Path $PSScriptRoot 'cecil_inventory\text'
)

$selected = @(
    'teb_montante_greatswords', 'teb_broken_lances', 'teb_noble_retinue',
    'teb_encarmine', 'teb_conqui_lancers', 'teb_kotrs',
    'teb_freelance_knights', 'teb_militia_knights', 'teb_roc_broswords',
    'teb_roc_gwatch', 'teb_roc_gunn', 'teb_venators', 'teb_vespero',
    'teb_origo', 'teb_duellist_hero', 'de_raker'
)

$manifestPath = Join-Path $PSScriptRoot 'imported_teb_cecil_asset_manifest.txt'
if (Test-Path $manifestPath) {
    foreach ($relative in Get-Content -LiteralPath $manifestPath) {
        $oldPath = Join-Path $project $relative
        if (Test-Path $oldPath) { Remove-Item -LiteralPath $oldPath -Force }
    }
}

$variantNames = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
Get-ChildItem -LiteralPath (Join-Path $project 'src\db\variants_tables') -Filter 'imported_teb_cecil_staged*.tsv' |
    ForEach-Object {
        $lines = Get-Content -LiteralPath $_.FullName | Select-Object -Skip 2
        foreach ($line in $lines) {
            $fields = $line -split "`t", -1
            if ($fields.Count -gt 2 -and $fields[2]) { [void] $variantNames.Add($fields[2]) }
        }
    }

$queue = [System.Collections.Generic.Queue[string]]::new()
foreach ($name in $variantNames) {
    $queue.Enqueue("variantmeshes/variantmeshdefinitions/$name.variantmeshdefinition")
}
$seen = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
$resolved = New-Object System.Collections.Generic.List[object]

while ($queue.Count -gt 0) {
    $relative = ($queue.Dequeue() -replace '\\', '/').TrimStart('/')
    if (-not $seen.Add($relative)) { continue }
    $found = $null
    foreach ($root in $sourceRoots) {
        $candidate = Join-Path $root ($relative -replace '/', '\')
        if (Test-Path $candidate) { $found = $candidate; break }
    }
    if (-not $found) { continue }
    $resolved.Add([pscustomobject]@{ Relative = $relative; Source = $found })
    if ($found -match '\.(variantmeshdefinition|wsmodel|material)$') {
        $content = Get-Content -LiteralPath $found -Raw
        $matches = [regex]::Matches($content, '(?i)VariantMeshes[\\/][^"''<>\r\n]+?\.(?:variantmeshdefinition|wsmodel|rigid_model_v2|xml\.material|dds)')
        foreach ($match in $matches) { $queue.Enqueue($match.Value) }
    }
}

$uiFiles = New-Object System.Collections.Generic.List[object]
foreach ($root in $sourceRoots) {
    $uiRoot = Join-Path $root 'ui'
    if (-not (Test-Path $uiRoot)) { continue }
    Get-ChildItem -LiteralPath $uiRoot -Recurse -File | ForEach-Object {
        $relative = $_.FullName.Substring($root.Length + 1) -replace '\\', '/'
        $match = $false
        foreach ($token in $selected) {
            if ($relative -like "*$token*") { $match = $true; break }
        }
        if ($relative -like '*portrait_settings__cataph_teb.bin' -or
            $relative -like '*portrait_settings_gra_de_raker.bin') { $match = $true }
        if ($match -and $relative -notlike '*_old*') {
            $uiFiles.Add([pscustomobject]@{ Relative = $relative; Source = $_.FullName })
        }
    }
}

$animationFiles = New-Object System.Collections.Generic.List[object]
$animationRoot = Join-Path $sourceRoots[0] 'animations'
if (Test-Path $animationRoot) {
    Get-ChildItem -LiteralPath $animationRoot -Recurse -File | Where-Object {
        $_.FullName -match 'teb_hr1_hu1_lance1h|teblance1h'
    } | ForEach-Object {
        $relative = $_.FullName.Substring($sourceRoots[0].Length + 1) -replace '\\', '/'
        $animationFiles.Add([pscustomobject]@{ Relative = $relative; Source = $_.FullName })
    }
}

$manifest = New-Object System.Collections.Generic.List[string]
$allItems = New-Object System.Collections.Generic.List[object]
foreach ($item in $resolved) { $allItems.Add($item) }
foreach ($item in $uiFiles) { $allItems.Add($item) }
foreach ($item in $animationFiles) { $allItems.Add($item) }
foreach ($item in $allItems) {
    $assetRelative = "assets/$($item.Relative)"
    $destination = Join-Path $project ($assetRelative -replace '/', '\')
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $destination) | Out-Null
    Copy-Item -LiteralPath $item.Source -Destination $destination -Force
    $manifest.Add($assetRelative)
}
$manifest | Sort-Object -Unique | Set-Content -LiteralPath $manifestPath -Encoding utf8

$customKeys = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
foreach ($token in $selected) { [void] $customKeys.Add($token) }
Get-ChildItem -LiteralPath (Join-Path $project 'src\db') -Recurse -Filter 'imported_teb_cecil_staged*.tsv' |
    ForEach-Object {
        foreach ($line in (Get-Content -LiteralPath $_.FullName | Select-Object -Skip 2)) {
            foreach ($field in ($line -split "`t", -1)) {
                if ($field -match '^(teb_|wh_.*de_raker|gra_de_raker|enable_charge_defence_clean$)') {
                    [void] $customKeys.Add($field)
                }
            }
        }
    }

$locRows = [ordered]@{}
$locHeader = $null
$locMeta = $null
foreach ($locRoot in $locRoots) {
    Get-ChildItem -LiteralPath $locRoot -Recurse -Filter '*.tsv' | ForEach-Object {
        $lines = Get-Content -LiteralPath $_.FullName
        if ($lines.Count -lt 3) { return }
        if (-not $locHeader) { $locHeader = $lines[0]; $locMeta = $lines[1] }
        foreach ($line in ($lines | Select-Object -Skip 2)) {
            if ([string]::IsNullOrWhiteSpace($line)) { continue }
            $key = ($line -split "`t", 2)[0]
            $match = $false
            foreach ($customKey in $customKeys) {
                if ($key.IndexOf($customKey, [System.StringComparison]::OrdinalIgnoreCase) -ge 0) {
                    $match = $true; break
                }
            }
            if ($match -and -not $locRows.Contains($key)) { $locRows[$key] = $line }
        }
    }
}

$locPath = Join-Path $project 'src\text\db\imported_teb_cecil_staged.loc.tsv'
$locMeta = $locMeta -replace ';text/.*$', ';text/db/imported_teb_cecil_staged.loc'
@($locHeader, $locMeta) + @($locRows.Values) | Set-Content -LiteralPath $locPath -Encoding utf8

"Variant/model assets copied: $($resolved.Count)"
"UI assets copied: $($uiFiles.Count)"
"Animation assets copied: $($animationFiles.Count)"
"Localization rows written: $($locRows.Count)"
