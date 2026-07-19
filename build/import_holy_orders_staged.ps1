$ErrorActionPreference = 'Stop'

$project = Split-Path -Parent $PSScriptRoot
$sources = @(
    Join-Path $PSScriptRoot 'outremer_inventory\db'
    Join-Path $PSScriptRoot 'holy_orders_inventory\db'
    Join-Path $PSScriptRoot 'odo_outremer_inventory\db'
)

$selectedUnits = @(
    'wh_main_brt_cav_knights_lazarite_0',
    'wh_main_brt_inf_knights_lazarite_0',
    'wh_main_brt_cav_knights_hospital_0',
    'wh_main_brt_inf_knights_hospital_0',
    'wh_main_brt_cav_knights_outremer_0',
    'wh_main_brt_inf_knights_outremer_0',
    'wh_main_brt_cav_knights_sepulchre_0',
    'wh_main_brt_inf_knights_sepulchre_0',
    'wh_main_brt_cav_knights_temple_0',
    'wh_main_brt_inf_knights_temple_0',
    'wh_main_brt_cav_poulain_knights_0',
    'wh_main_brt_inf_poulain_knights_0',
    'wh_main_brt_cav_knights_ibelin_ror_0'
)

$excludedPatterns = @(
    'building_', 'recruitment', 'mercenary', 'custom_battle',
    'faction_agent_permitted', 'agent_subtypes_to_faction',
    'campaign_group', 'campaign_to_agent_subtypes', 'starting_',
    'armed_citizenry', 'units_to_groupings_military_permissions',
    'units_to_exclusive_faction_permissions', 'unit_set_to_unit_junctions',
    'unit_set_to_mp_unit_caps', 'unit_sets_tables', 'unit_set_',
    'effect_bonus_value_ids_unit_sets', 'effect_bonus_value_unit_set',
    'special_ability_groups_to_units', 'ui_effect_excluded_units_and_sets',
    'ritual', 'pooled_resource', 'technology_', 'missions_tables',
    'incidents_tables', 'dilemmas_tables', 'spawnable_force',
    'conditionally_spawnable', 'faction_rebellion_units',
    'frontend_faction_leaders', 'unique_agent', 'unit_lists_tables',
    'unit_to_unit_list', 'battle_set_piece', 'cdir_events_',
    'effect_bundles_to_effects'
)

$anchoredTables = @(
    'land_units_tables', 'main_units_tables', 'unit_variants_tables',
    'unit_variants_colours_tables',
    'land_units_to_unit_abilites_junctions_tables',
    'land_units_to_battle_personalities_junctions_tables',
    'ui_unit_bullet_point_unit_overrides_tables',
    'campaign_map_attrition_unit_immunities_tables',
    'battle_currency_units_cost_values_tables',
    'cdir_military_generator_unit_qualities_tables',
    'loading_screen_quotes_to_units_tables'
)

$secondColumnDriverTables = @(
    'land_units_to_unit_abilites_junctions_tables',
    'land_units_to_battle_personalities_junctions_tables',
    'unit_attributes_to_groups_junctions_tables',
    'ui_unit_bullet_point_unit_overrides_tables',
    'campaign_map_attrition_unit_immunities_tables',
    'loading_screen_quotes_to_units_tables',
    'special_ability_to_special_ability_phase_junctions_tables'
)

function Is-ExcludedTable([string] $table) {
    foreach ($pattern in $excludedPatterns) {
        if ($table -like "*$pattern*") { return $true }
    }
    return $false
}

function Is-CustomKey([string] $value) {
    return $value -match '(?i)(lazarite|hospital|outremer|sepulchre|temple|poulain|ibelin|stalwart_defenders|swarm_of_flies|deliverance|glory_and_honor)'
}

$records = New-Object System.Collections.Generic.List[object]
foreach ($source in $sources) {
    Get-ChildItem -LiteralPath $source -Recurse -Filter '*.tsv' | ForEach-Object {
        $table = Split-Path -Leaf (Split-Path -Parent $_.FullName)
        if (Is-ExcludedTable $table) { return }
        $lines = Get-Content -LiteralPath $_.FullName
        if ($lines.Count -lt 3) { return }
        for ($i = 2; $i -lt $lines.Count; $i++) {
            if ([string]::IsNullOrWhiteSpace($lines[$i])) { continue }
            $records.Add([pscustomobject]@{
                Table = $table
                Header = $lines[0]
                Meta = $lines[1]
                Line = $lines[$i]
                Fields = @($lines[$i] -split "`t", -1)
                Included = $false
            })
        }
    }
}

$known = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
foreach ($key in $selectedUnits) { [void] $known.Add($key) }

$changed = $true
while ($changed) {
    $changed = $false
    foreach ($record in $records) {
        if ($record.Included) { continue }
        $matches = $false
        if ($record.Table -like 'unit_description_*_texts_tables') {
            $matches = $known.Contains($record.Fields[0])
        } elseif ($anchoredTables -contains $record.Table) {
            foreach ($field in $record.Fields) {
                if ($selectedUnits -contains $field) { $matches = $true; break }
            }
        } elseif ($secondColumnDriverTables -contains $record.Table) {
            if ($record.Fields.Count -gt 1) { $matches = $known.Contains($record.Fields[1]) }
        } else {
            $matches = $known.Contains($record.Fields[0])
        }
        if (-not $matches) { continue }

        $record.Included = $true
        $changed = $true
        foreach ($field in $record.Fields) {
            if ((Is-CustomKey $field) -and $known.Add($field)) { $changed = $true }
        }
    }
}

$outputRoot = Join-Path $project 'src\db'
Get-ChildItem -LiteralPath $outputRoot -Recurse -Filter 'imported_holy_orders_staged*.tsv' -ErrorAction SilentlyContinue |
    Remove-Item -Force

$groups = $records | Where-Object Included | Group-Object Table
foreach ($group in $groups) {
    $signatures = $group.Group | Group-Object { $_.Header + "`n" + ($_.Meta -replace ';db/.*$', '') }
    $index = 1
    foreach ($signature in $signatures) {
        $first = $signature.Group[0]
        $dir = Join-Path $outputRoot $group.Name
        New-Item -ItemType Directory -Force -Path $dir | Out-Null
        $suffix = if ($signatures.Count -gt 1) { "_{0:d2}" -f $index } else { '' }
        $path = Join-Path $dir "imported_holy_orders_staged$suffix.tsv"
        $meta = $first.Meta -replace ';db/.*$', ";db/$($group.Name)/imported_holy_orders_staged$suffix"
        @($first.Header, $meta) + @($signature.Group.Line | Sort-Object -Unique) |
            Set-Content -LiteralPath $path -Encoding utf8
        $index++
    }
}

$records | Where-Object Included | Group-Object Table | Sort-Object Name |
    ForEach-Object { [pscustomobject]@{ Table = $_.Name; Rows = $_.Count } } |
    Format-Table -AutoSize
"Custom keys discovered: $($known.Count)"
"Tables written: $($groups.Count)"
