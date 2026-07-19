# Dastan's Bretonnia Pack

A Total War: WARHAMMER III unit pack for Bretonnia.

The current added-unit roster and recruitment wiring are tracked in
[`docs/UNIT_ROSTER.md`](docs/UNIT_ROSTER.md).

## Implemented units

### The Crownseekers of d'Artaud (Questing Knights)

Regiment of Renown based on Rank 9 Questing Knights.

- Armour-Piercing
- Anti-Infantry (+10 bonus vs infantry)
- Magical Attacks
- 20% Spell Resistance
- Strider
- The Quest Unbroken: below 50% health, grants +8 Leadership,
  +8 Melee Defence, and +10% Weapon Strength.
- Unlocks for Regiment of Renown recruitment at character rank 30.
- Purple and black unit-variant colours.

The supplied portrait is included as a 60x130 in-game unit card.

### Chevaliers de la Damoiselle de Guerre (Knights Errant)

Regiment of Renown based on Rank 9 Knights Errant.

- Unbreakable
- +4 Weapon Strength
- +4 Melee Attack
- For the Damoiselle!: at 25% health or lower, grants +5 Melee Attack,
  -5 Melee Defence, and +7 Charge Bonus.
- Unlocks for Regiment of Renown recruitment at character rank 13.

## Vanilla RoR changes

- Companions of Quenelles: +8 Weapon Strength, +3 Melee Attack,
  Flaming Attacks, new portrait, unlock rank 27.
- Knights of the Lionhearted: unlock rank 23.
- Defenders of the Fleur-de-lis: +5 Melee Defence, new portrait,
  unlock rank 19.
- Crownseekers of d'Artaud: unlock rank 30.

## Personal-use imported regiments

The following units and their associated data and assets were extracted from
the user-provided packs in `extra_packs/` for personal use:

- Guardians of Arden Forest
- Guillaume's Castellans
- The Seven of Salles (Tier 5)
- Vanquishers of the Black Grail
- Wardens of the Shroud
- Bloodwind's Dissectors
- Fastric's Skylance (Pegasus Knights)
- The Skyhost (Royal Pegasus Knights)

Only these selected unit records are imported. The duplicate Royal Pegasus
version of Fastric's Skylance is excluded.

The Seven of Salles are customized to 60 Melee Attack and 160 Weapon
Strength, split into 120 base damage and 40 armour-piercing damage.

## Staged standard units

The following definitions and assets are imported from the user-provided
Zayli compilation, but are intentionally unavailable in campaign recruitment,
Regiments of Renown pools, and Custom Battle until their recruitment paths are
designed:

- Knights of the Realm (Swords)
- Mounted Squires
- Foot Knights of the Realm
- Foot Grail Knights

## Staged TEB and de Raker content

The following definitions and assets are imported from the user-provided
`!ak_teb3` and `gra_cecil_gastonne` packs, but have no campaign recruitment,
Regiment of Renown pool, faction permission, unit-set, or Custom Battle
assignment yet:

- Knight Duellist Encarmine (hero, including the Duelist agent and mount chain)
- Sir de Raker (hero; foot, barded warhorse, and Pegasus variants)
- Vespero's Vendetta (Duellists)
- Montante Swordsmen
- The Prince's Own (Black Watch)
- Knights of Origo
- Gunnslieb's Rustlers (Light Scouts)
- Lancers
- Carlsson Militia
- Broken Lances
- Freelance Knights
- Knights of the Righteous Spear
- Knights Encarmine
- Ussingen Challengers (Broken Lances)
- Noble Retinue
- Voland's Venators

## Staged Outremer holy orders

The following unit definitions and assets are imported from the user-provided
Outremer and Holy Orders packs. They remain unavailable through campaign
recruitment, faction permissions, Regiments of Renown pools, unit sets, and
Custom Battle until their eventual roster integration is designed:

- Knights of Lazarus (infantry and cavalry)
- Knights of the Hospital (infantry and cavalry)
- Knights of the Outremer (infantry and cavalry)
- Canons/Knights of the Holy Sepulchre (infantry and cavalry)
- Knights of the Temple (infantry and cavalry)
- Poulain Knights (infantry and cavalry)
- Knights of Ibelin

## Build

The import-ready tables live under `src/`. They are imported into the pack
with RPFM using the current WARHAMMER III schema.

The generated mod pack is:

`build/dastans_bretonnia_pack.pack`
