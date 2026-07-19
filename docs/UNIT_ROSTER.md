# Added Unit and Recruitment Ledger

This file records every new unit definition currently shipped by the mod and
the recruitment wiring present in `src/` and `assets/script/`. Update it when a
unit is added, removed, renamed, or assigned to a new recruitment source.

`Unit-set classification` is not a recruitment source. A unit marked
**Not currently recruitable** has no building, mercenary/RoR-pool injection,
faction permission, or other campaign recruitment entry in this project.

## Native Regiments of Renown

| Unit | Database key | Current recruitment | Custom Battle |
|---|---|---|---|
| The Crownseekers of d’Artaud (Questing Knights) | `dastan_brt_cav_crownseekers_ror_0` | Standard Bretonnian RoR discovery, rank 30. The project defines the rank restriction and marks the unit as RoR, but does not add a separate mercenary-pool row or scripted injection. | Bretonnia |
| Chevaliers de la Damoiselle de Guerre (Knights Errant) | `dastan_brt_cav_chevaliers_damoiselle_ror_0` | Standard Bretonnian RoR discovery, rank 13. The project defines the rank restriction and marks the unit as RoR, but does not add a separate mercenary-pool row or scripted injection. | Bretonnia |

## Imported Regiments of Renown

These units are attached to `wh_dlc07_brt_units_of_renown_pool` and are also
added to the `renown` mercenary pool on the first campaign tick for:

- Bretonnia — `wh_main_brt_bretonnia`
- Bordeleaux — `wh_main_brt_bordeleaux`
- Carcassonne — `wh_main_brt_carcassonne`
- Chevaliers de Lyonesse — `wh2_dlc14_brt_chevaliers_de_lyonesse`

| Unit | Database key | Unlock rank | Source pack |
|---|---|---:|---|
| Guardians of Arden Forest (Knights Errant) | `alexx_brt_cav_knights_errant_ror` | 15 | `alexx_ror.pack` |
| Fastric's Skylance (Pegasus Knights) | `mrd_brt_cav_pegasus_knights_1_ror` | 24 | `MRD_Bretonnia_ROR_unit_pack.pack` |
| Guillaume's Castellans (Knights of the Realm — Morning Stars) | `mrd_brt_morningstar_knights_ror` | 26 | `MRD_Bretonnia_ROR_unit_pack.pack` |
| Wardens of the Shroud (Grail Knights) | `mrd_brt_cav_grail_knights_2_ror` | 30 | `MRD_Bretonnia_ROR_unit_pack.pack` |
| Vanquishers of the Black Grail (Grail Knights) | `mrd_brt_cav_grail_knights_1_ror` | 32 | `MRD_Bretonnia_ROR_unit_pack.pack` |
| The Seven of Salles (Grail Guardians) | `mrd_brt_cav_grail_guardians_ror` | 34 | `MRD_Bretonnia_ROR_unit_pack.pack` |
| The Skyhost (Royal Pegasus Knights) | `mrd_brt_cav_royal_pegasus_knights_ror` | 36 | `MRD_Bretonnia_ROR_unit_pack.pack` |
| Bloodwind's Dissectors (Royal Hippogryph Knights) | `mrd_brt_bloodwind_hippogryph_ror` | 38 | `MRD_Bretonnia_ROR_unit_pack.pack` |

## Staged Zayli Units

All units in this section are **not currently recruitable** and are not
available in Custom Battle. Their unit-set rows are retained only for
classification and effect targeting.

| Unit | Database key | Source pack |
|---|---|---|
| Knights of the Realm (Swords) | `zayli_knights_of_the_realm_swords` | `!!!!!Zayli_Complete_Mod_Compilation.pack` |
| Mounted Squires | `zayli_mounted_squires` | `!!!!!Zayli_Complete_Mod_Compilation.pack` |
| Foot Knights of the Realm | `zayli_foot_knight` | `!!!!!Zayli_Complete_Mod_Compilation.pack` |
| Foot Grail Knights | `zayli_paladins` | `!!!!!Zayli_Complete_Mod_Compilation.pack` |

## Staged TEB and de Raker Units

All units and heroes in this section are **not currently recruitable** and are
not available in Custom Battle. Mount battle variants are listed with their
parent hero rather than as separate recruitable units.

| Unit or hero | Database key or keys | Source pack |
|---|---|---|
| Knight Duellist Encarmine / Master Duellist | `teb_duellist_hero`, `teb_duellist_hero_horse`, `teb_duellist_hero_bhorse`, `teb_duellist_hero_encarmine` | `!ak_teb3.pack` |
| Sir de Raker | `wh_main_brt_cha_de_raker_0`, `wh_main_brt_cha_de_raker_1`, `wh_main_brt_cha_de_raker_2` | `gra_cecil_gastonne.pack` |
| Vespero's Vendetta (Duellists) | `teb_vespero` | `!ak_teb3.pack` |
| Montante Swordsmen | `teb_montante_greatswords` | `!ak_teb3.pack` |
| The Prince's Own (Black Watch) | `teb_roc_gwatch` | `!ak_teb3.pack` |
| Knights of Origo | `teb_origo` | `!ak_teb3.pack` |
| Gunnslieb's Rustlers (Light Scouts) | `teb_roc_gunn` | `!ak_teb3.pack` |
| Lancers | `teb_conqui_lancers` | `!ak_teb3.pack` |
| Carlsson Militia | `teb_militia_knights` | `!ak_teb3.pack` |
| Broken Lances | `teb_broken_lances` | `!ak_teb3.pack` |
| Freelance Knights | `teb_freelance_knights` | `!ak_teb3.pack` |
| Knights of the Righteous Spear | `teb_kotrs` | `!ak_teb3.pack` |
| Knights Encarmine | `teb_encarmine` | `!ak_teb3.pack` |
| Ussingen Challengers (Broken Lances) | `teb_roc_broswords` | `!ak_teb3.pack` |
| Noble Retinue | `teb_noble_retinue` | `!ak_teb3.pack` |
| Voland's Venators | `teb_venators` | `!ak_teb3.pack` |

## Staged Outremer Holy Orders

All units in this section are **not currently recruitable** and are not
available in Custom Battle.

| Unit | Database key | Source pack |
|---|---|---|
| Knights of Lazarus — cavalry | `wh_main_brt_cav_knights_lazarite_0` | `gra_holy_orders.pack` |
| Knights of Lazarus — infantry | `wh_main_brt_inf_knights_lazarite_0` | `gra_holy_orders.pack` |
| Knights of the Hospital — cavalry | `wh_main_brt_cav_knights_hospital_0` | `gra_holy_orders.pack` |
| Knights of the Hospital — infantry | `wh_main_brt_inf_knights_hospital_0` | `gra_holy_orders.pack` |
| Knights of the Outremer — cavalry | `wh_main_brt_cav_knights_outremer_0` | `!!gra_outremer.pack` |
| Knights of the Outremer — infantry | `wh_main_brt_inf_knights_outremer_0` | `!!gra_outremer.pack` |
| Knights of the Holy Sepulchre — cavalry | `wh_main_brt_cav_knights_sepulchre_0` | `gra_holy_orders.pack` |
| Canons of the Holy Sepulchre — infantry | `wh_main_brt_inf_knights_sepulchre_0` | `gra_holy_orders.pack` |
| Knights of the Temple — cavalry | `wh_main_brt_cav_knights_temple_0` | `gra_holy_orders.pack` |
| Knights of the Temple — infantry | `wh_main_brt_inf_knights_temple_0` | `gra_holy_orders.pack` |
| Poulain Knights — cavalry | `wh_main_brt_cav_poulain_knights_0` | `!!gra_outremer.pack` |
| Poulain Knights — infantry | `wh_main_brt_inf_poulain_knights_0` | `!!gra_outremer.pack` |
| Knights of Ibelin (Poulain Knights) | `wh_main_brt_cav_knights_ibelin_ror_0` | `!!gra_outremer.pack` |

## Recruitment implementation references

- Rank gates: `src/db/campaign_mercenary_unit_character_level_restrictions_tables/`
- RoR pool rows: `src/db/mercenary_pool_to_groups_junctions_tables/` and
  `src/db/mercenary_unit_groups_tables/`
- Imported RoR campaign injection:
  `assets/script/campaign/mod/dastan_imported_personal_rors.lua`
- Custom Battle permissions: `src/db/units_custom_battle_permissions_tables/`
- Unit classifications: `src/db/unit_set_to_unit_junctions_tables/`
