$ErrorActionPreference = 'Stop'

$project = Split-Path -Parent $PSScriptRoot
$sourceRoots = @(
    Join-Path $PSScriptRoot 'outremer_assets_full'
    Join-Path $PSScriptRoot 'holy_orders_assets_full'
    Join-Path $PSScriptRoot 'odo_outremer_assets_full'
)
$locRoots = @(
    Join-Path $PSScriptRoot 'outremer_inventory\text'
    Join-Path $PSScriptRoot 'holy_orders_inventory\text'
    Join-Path $PSScriptRoot 'odo_outremer_inventory\text'
)
$tokens = @(
    'knights_lazarite', 'knights_hospital', 'knights_outremer',
    'knights_sepulchre', 'knights_temple', 'poulain_knights',
    'knights_ibelin', 'lazarite', 'stalwart_defenders',
    'outremer_guardians', 'swarm_of_flies', 'deliverance',
    'glory_and_honor'
)
$selectedUnitKeys = @(
    'wh_main_brt_cav_knights_lazarite_0', 'wh_main_brt_inf_knights_lazarite_0',
    'wh_main_brt_cav_knights_hospital_0', 'wh_main_brt_inf_knights_hospital_0',
    'wh_main_brt_cav_knights_outremer_0', 'wh_main_brt_inf_knights_outremer_0',
    'wh_main_brt_cav_knights_sepulchre_0', 'wh_main_brt_inf_knights_sepulchre_0',
    'wh_main_brt_cav_knights_temple_0', 'wh_main_brt_inf_knights_temple_0',
    'wh_main_brt_cav_poulain_knights_0', 'wh_main_brt_inf_poulain_knights_0',
    'wh_main_brt_cav_knights_ibelin_ror_0'
)

$manifestPath = Join-Path $PSScriptRoot 'imported_holy_orders_asset_manifest.txt'
if (Test-Path $manifestPath) {
    foreach ($relative in Get-Content -LiteralPath $manifestPath) {
        $oldPath = Join-Path $project $relative
        if (Test-Path $oldPath) { Remove-Item -LiteralPath $oldPath -Force }
    }
}

$variantNames = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
Get-ChildItem -LiteralPath (Join-Path $project 'src\db\variants_tables') -Filter 'imported_holy_orders_staged*.tsv' |
    ForEach-Object {
        foreach ($line in (Get-Content -LiteralPath $_.FullName | Select-Object -Skip 2)) {
            $fields = $line -split "`t", -1
            if ($fields.Count -gt 2 -and $fields[2]) { [void] $variantNames.Add($fields[2]) }
        }
    }

$queue = [System.Collections.Generic.Queue[string]]::new()
foreach ($name in $variantNames) {
    $queue.Enqueue("variantmeshes/variantmeshdefinitions/$name.variantmeshdefinition")
}
foreach ($index in '01', '02', '03') {
    $queue.Enqueue("variantmeshes/wh_variantmodels/hu1/brt/brt_knights_outremer/head/brt_knights_outremer_mask_$index.wsmodel")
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
        $match = $relative -like '*portrait_settings*.bin'
        foreach ($token in $tokens) {
            if ($relative -like "*$token*") { $match = $true; break }
        }
        if ($match) {
            $uiFiles.Add([pscustomobject]@{ Relative = $relative; Source = $_.FullName })
        }
    }
}

$manifest = New-Object System.Collections.Generic.List[string]
$allItems = New-Object System.Collections.Generic.List[object]
foreach ($item in $resolved) { $allItems.Add($item) }
foreach ($item in $uiFiles) { $allItems.Add($item) }
foreach ($item in $allItems) {
    $assetRelative = "assets/$($item.Relative)"
    $destination = Join-Path $project ($assetRelative -replace '/', '\')
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $destination) | Out-Null
    Copy-Item -LiteralPath $item.Source -Destination $destination -Force
    $manifest.Add($assetRelative)
}

# The source Outremer VMD points its mask entries at the Poulain folder even
# though the referenced models are stored in the Outremer folder.
$outremerVmd = Join-Path $project 'assets\variantmeshes\variantmeshdefinitions\brt_knights_outremer_base.variantmeshdefinition'
if (Test-Path $outremerVmd) {
    $vmdText = Get-Content -LiteralPath $outremerVmd -Raw
    $vmdText = $vmdText.Replace(
        'VariantMeshes\wh_variantmodels\hu1\brt\brt_poulain_knights\head\brt_knights_outremer_mask_',
        'VariantMeshes\wh_variantmodels\hu1\brt\brt_knights_outremer\head\brt_knights_outremer_mask_'
    )
    Set-Content -LiteralPath $outremerVmd -Value $vmdText -Encoding utf8 -NoNewline
}
$manifest | Sort-Object -Unique | Set-Content -LiteralPath $manifestPath -Encoding utf8

$customKeys = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
foreach ($key in $selectedUnitKeys) { [void] $customKeys.Add($key) }
Get-ChildItem -LiteralPath (Join-Path $project 'src\db') -Recurse -Filter 'imported_holy_orders_staged*.tsv' |
    ForEach-Object {
        foreach ($line in (Get-Content -LiteralPath $_.FullName | Select-Object -Skip 2)) {
            foreach ($field in ($line -split "`t", -1)) {
                if ($field -match '(?i)(lazarite|hospital|outremer|sepulchre|temple|poulain|ibelin|stalwart_defenders|swarm_of_flies|deliverance|glory_and_honor)') {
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

$locPath = Join-Path $project 'src\text\db\imported_holy_orders_staged.loc.tsv'
$locMeta = $locMeta -replace ';text/.*$', ';text/db/imported_holy_orders_staged.loc'
@($locHeader, $locMeta) + @($locRows.Values) | Set-Content -LiteralPath $locPath -Encoding utf8

"Variant/model assets copied: $($resolved.Count)"
"UI assets copied: $($uiFiles.Count)"
"Localization rows written: $($locRows.Count)"
