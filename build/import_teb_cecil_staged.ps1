$ErrorActionPreference = 'Stop'

$project = Split-Path -Parent $PSScriptRoot
$sources = @(
    Join-Path $PSScriptRoot 'teb_inventory\db'
    Join-Path $PSScriptRoot 'cecil_inventory\db'
)

$selectedUnits = @(
    'teb_montante_greatswords',
    'teb_broken_lances',
    'teb_noble_retinue',
    'teb_encarmine',
    'teb_conqui_lancers',
    'teb_kotrs',
    'teb_freelance_knights',
    'teb_militia_knights',
    'teb_roc_broswords',
    'teb_roc_gwatch',
    'teb_roc_gunn',
    'teb_venators',
    'teb_vespero',
    'teb_origo',
    'teb_duellist_hero',
    'teb_duellist_hero_horse',
    'teb_duellist_hero_bhorse',
    'teb_duellist_hero_encarmine',
    'wh_main_brt_cha_de_raker_0',
    'wh_main_brt_cha_de_raker_1',
    'wh_main_brt_cha_de_raker_2'
)

# These tables expose, recruit, spawn, or assign content. The imported definitions
# intentionally remain dormant until a later integration pass.
$excludedPatterns = @(
    'building_',
    'recruitment',
    'mercenary',
    'custom_battle',
    'faction_agent_permitted',
    'agent_subtypes_to_faction',
    'campaign_group_unique_agents',
    'starting_',
    'armed_citizenry',
    'units_to_groupings_military_permissions',
    'units_to_exclusive_faction_permissions',
    'unit_set_to_unit_junctions',
    'unit_set_to_mp_unit_caps',
    'ritual',
    'pooled_resource',
    'technology_',
    'effect_bundles_to_effects',
    'campaign_to_agent_subtypes',
    'campaign_group',
    'conditionally_spawnable',
    'spawnable_force',
    'faction_rebellion_units',
    'frontend_faction_leaders',
    'battle_set_piece',
    'cdir_events_',
    'unique_agent',
    'unit_lists_tables',
    'unit_to_unit_list',
    'unit_sets_tables',
    'unit_set_',
    'effect_bonus_value_ids_unit_sets',
    'effect_bonus_value_unit_set',
    'special_ability_groups_to_units',
    'ui_effect_excluded_units_and_sets',
    'missions_tables',
    'incidents_tables',
    'dilemmas_tables'
)

$anchoredTables = @(
    'land_units_tables',
    'main_units_tables',
    'unit_variants_tables',
    'unit_variants_colours_tables',
    'land_units_to_unit_abilites_junctions_tables',
    'ui_unit_bullet_point_unit_overrides_tables',
    'campaign_map_attrition_unit_immunities_tables',
    'battle_currency_units_cost_values_tables',
    'cdir_military_generator_unit_qualities_tables',
    'loading_screen_quotes_to_units_tables',
    'agent_subtypes_tables',
    'agent_uniforms_tables',
    'ancillaries_included_agent_subtypes_tables',
    'character_skill_node_links_tables',
    'character_skill_node_set_items_tables',
    'character_skill_node_sets_tables',
    'character_skill_nodes_tables',
    'character_skill_nodes_skill_locks_tables',
    'character_skill_node_ancillary_locks_tables'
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

function Is-SelectedAnchor([string] $field) {
    if ($selectedUnits -contains $field) { return $true }
    if ($field -like 'teb_duellist_hero*') { return $true }
    if ($field -like '*de_raker*') { return $true }
    return $false
}

function Is-ExcludedTable([string] $table) {
    foreach ($pattern in $excludedPatterns) {
        if ($table -like "*$pattern*") { return $true }
    }
    return $false
}

function Is-CustomKey([string] $value) {
    return $value -match '^(teb_|wh_.*de_raker|gra_de_raker|enable_charge_defence_clean$)'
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
        if ($anchoredTables -contains $record.Table) {
            foreach ($field in $record.Fields) {
                if (Is-SelectedAnchor $field) { $matches = $true; break }
            }
        } elseif ($record.Table -eq 'character_skill_node_links_tables') {
            foreach ($field in $record.Fields) {
                if ($known.Contains($field)) { $matches = $true; break }
            }
        } elseif ($secondColumnDriverTables -contains $record.Table) {
            if ($record.Fields.Count -gt 1) { $matches = $known.Contains($record.Fields[1]) }
        } else {
            $matches = $known.Contains($record.Fields[0])
        }
        if (-not $matches) { continue }

        if ($anchoredTables -contains $record.Table) {
            $unitMatch = $false
            foreach ($field in $record.Fields) {
                if (Is-SelectedAnchor $field) { $unitMatch = $true; break }
            }
            if (-not $unitMatch) { continue }
        }

        $record.Included = $true
        $changed = $true
        foreach ($field in $record.Fields) {
            if ((Is-CustomKey $field) -and $known.Add($field)) { $changed = $true }
        }
    }
}

$outputRoot = Join-Path $project 'src\db'
Get-ChildItem -LiteralPath $outputRoot -Recurse -Filter 'imported_teb_cecil_staged*.tsv' -ErrorAction SilentlyContinue |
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
        $path = Join-Path $dir "imported_teb_cecil_staged$suffix.tsv"
        $meta = $first.Meta -replace ';db/.*$', ";db/$($group.Name)/imported_teb_cecil_staged$suffix"
        $uniqueLines = $signature.Group.Line | Sort-Object -Unique
        @($first.Header, $meta) + $uniqueLines | Set-Content -LiteralPath $path -Encoding utf8
        $index++
    }
}

$summary = $records | Where-Object Included | Group-Object Table | Sort-Object Name |
    ForEach-Object { [pscustomobject]@{ Table = $_.Name; Rows = $_.Count } }
$summary | Format-Table -AutoSize
"Custom keys discovered: $($known.Count)"
"Tables written: $($groups.Count)"
