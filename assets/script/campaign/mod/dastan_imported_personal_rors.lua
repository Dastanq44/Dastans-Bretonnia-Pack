local function dastan_add_imported_personal_rors()
    if cm:get_saved_value("dastan_imported_personal_rors_enabled") then
        return
    end

    local factions = {
        "wh_main_brt_bretonnia",
        "wh_main_brt_bordeleaux",
        "wh_main_brt_carcassonne",
        "wh2_dlc14_brt_chevaliers_de_lyonesse"
    }

    local units = {
        "alexx_brt_cav_knights_errant_ror",
        "mrd_brt_morningstar_knights_ror",
        "mrd_brt_cav_grail_guardians_ror",
        "mrd_brt_cav_grail_knights_1_ror",
        "mrd_brt_cav_grail_knights_2_ror",
        "mrd_brt_bloodwind_hippogryph_ror",
        "mrd_brt_cav_pegasus_knights_1_ror",
        "mrd_brt_cav_royal_pegasus_knights_ror"
    }

    for _, faction_key in ipairs(factions) do
        local faction = cm:get_faction(faction_key)

        if faction and not faction:is_null_interface() then
            for _, unit_key in ipairs(units) do
                cm:add_unit_to_faction_mercenary_pool(
                    faction,
                    unit_key,
                    "renown",
                    1,
                    100,
                    1,
                    0.1,
                    "",
                    "",
                    "",
                    true,
                    unit_key
                )
            end
        end
    end

    cm:set_saved_value("dastan_imported_personal_rors_enabled", true)
end

cm:add_first_tick_callback(dastan_add_imported_personal_rors)
