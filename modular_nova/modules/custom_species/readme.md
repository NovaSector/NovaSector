https://github.com/NovaSector/NovaSector/pull/7944

## Custom Species

Module ID: CUSTOM_SPECIES

### Description:

Replaces most of our cosmetic species with one Custom species. Players pick each limb in the Body Builder tab, and
species mechanics (breathing, blood, special organs) are free heritage quirks. Enabled with `CUSTOM_SPECIES_ENABLED`.

- **Custom species** (`custom_species.dm`): limbs are stored in DNA and set up by `resolve_from_dna()`.
- **Presets** (`species_preset.dm`, `presets.dm`): replace the old species. Limbs, mutant parts and identity are read from `legacy_species_type`.
  Teshari and Vox Primalis are `frame_locked`, so they only count as their species with all six of their own limbs.
- **Heritage** (`heritage.dm`): makes `is_species()` and macros like `isvox()` treat a custom character as their preset's species.
- **Heritage quirks** (`heritage_quirks/`): organs, traits and vars taken from `source_species`. Two quirks conflict if they claim the same organ slot or var.
- **Body Builder** (`body_builder_middleware.dm`, `custom_limb_preferences.dm`): replaces the Character and Augments+ tabs while the config is on.
- **Typing bubbles** (`typing_bubble.dm`): picked on the Heritage tab. To add one, put its four states (`nova_name0` to `nova_name3`) in
  `typing_bubbles.dmi` and add it to `GLOB.selectable_typing_bubbles`.
- **Migration** (`migration.dm`): moves each character to the Custom species the first time it loads, if its species has a preset.
  Genitals keep their "uses skin color" setting, even if the old species ignored it. Turning the config off doesn't undo migration.
- **Hook checks** (`hook_checks.dm`): tests a custom body against DNA copies, limb regrowth and species changes. Used by the unit tests and
  the "Custom Species: Check Body" debug verb.

### Adding a species

1. Add a preset to `presets.dm`.
2. Add heritage quirks for anything that makes the species different, usually one for biology and one for diet.
3. Run the unit tests. `species_preset_parity` lists any differences it finds that no quirk covers.

Limbs from preset species are added to the picker automatically. For any other limb set, set `pref_style_name` on each bodypart.

### Checking for species

Don't check `dna.species` with `istype()`. Custom characters are always `/datum/species/custom`, so the check fails without an error.

- For mobs, use `is_species()` or a macro like `islizard()`.
- For DNA, use `get_effective_species_type()`.
- For preferences, use `get_identity_species()` or `get_species_identity_id()`.

### Mirroring

Changes to a preset species' limbs, mutant parts, languages, or anything its heritage quirks already cover carry over automatically.
Saved limbs that no longer exist become Human. Run the unit tests after each mirror, and look out for:

- **New `istype()` checks on `dna.species`:** no test catches these, so search the diff for them.
- **New traits, organs or vars on a preset species:** if `species_preset_parity` fails, add them to the matching heritage quirk. New vars are
  only checked if they're in the test's `compared_vars` or `compared_list_vars`.
- **New mutant parts:** if `species_preset_parity` fails, add them to `/datum/species/custom/get_default_mutant_bodyparts()`.
- **New species:** these can stay separate or get a preset. Either way, add them to `ROUNDSTART_RACES` to make them available.
- **New digitigrade legs:** set `digitigrade_type`. We use that instead of the component from tg#98426.

Until the old species are removed, the limb augments and whitelists in `species_limbs.dm` still need to be updated by hand.

### TG Proc/File Changes:

- `code/__HELPERS/mobs.dm`: `is_species()`, `ishumanbasic()`
- `code/controllers/subsystem/processing/quirks.dm`: `GLOB.quirk_blacklist`, random quirks skip heritage
- `code/datums/dna/dna.dm`: `set_species()`
- `code/datums/emotes.dm`: species-restricted emotes
- `code/modules/client/preferences.dm`: quirk item preview toggle, `validate_quirks()`
- `code/modules/client/preferences/species.dm`: `init_possible_values()`, species data
- `code/modules/client/preferences/middleware/jobs.dm`: `get_unavailable_jobs_for_species()`
- `code/modules/client/preferences/middleware/quirks.dm`: `heritage_quirk` data, species checks use `can_be_taken_by()`
- `code/modules/client/preferences/middleware/species.dm`: `create_spritesheets()`
- `code/modules/clothing/neck/pearl.dm`: resets limbs with `reset_bodypart_overrides()`
- `code/modules/mob/dead/new_player/preferences_setup.dm`: Oversized preview fix
- `code/modules/mob/living/carbon/human/_species.dm`: `replace_body()`
- `code/modules/mob/living/carbon/human/human_update_icons.dm`: worn icons use `generate_custom_worn_icon()` on the mob
- `code/modules/mob/living/carbon/human/species_types/felinid.dm`: purrbation skips custom species
- `code/modules/mob/living/living_say.dm`, `code/modules/tgui_input/say_modal/typing.dm`: use `get_bubble_icon_file()`

### Modular Overrides:

- `modular_nova/master_files/code/datums/quirks/_quirk.dm`: `give_item_to_holder()`, `give_item_to_holder_nova()`
- `modular_nova/master_files/code/datums/quirks/neutral_quirks/breather/breather_quirk.dm`: `var/heritage_quirk`
- `modular_nova/master_files/code/modules/client/preferences/blood_type.dm`: blood type can come from heritage
- `modular_nova/master_files/code/modules/client/preferences/middleware/food.dm`: food preferences can be blocked by heritage
- `modular_nova/master_files/code/modules/client/preferences/middleware/languages.dm`: uses the preset's species
- `modular_nova/master_files/code/modules/client/preferences/middleware/limbs_and_markings.dm`: augment slot, implant and species checks
- `modular_nova/master_files/code/modules/client/preferences/mutant_parts.dm`: skin tone toggle, pod hair
- `modular_nova/master_files/code/modules/client/preferences_savefile.dm`: runs the migration

### Defines:

- `code/__DEFINES/~nova_defines/DNA.dm`: `FEATURE_HERITAGE`, `FEATURE_HERITAGE_QUIRKS`, `FEATURE_CUSTOM_LIMB()`, `FEATURE_CUSTOM_MUTANT_SKIN`, `SPECIES_CUSTOM`

### Included files that are not contained in this module:

- `modular_nova/modules/customization/modules/mob/living/carbon/human/custom_bodytype.dm`: clothing sprites now come from the bodypart, not the species
- `modular_nova/modules/customization/modules/client/augment/`: augment slots, implants and organs
- `tgui/packages/tgui/interfaces/PreferencesMenu/CharacterPreferences/`: `BodyBuilderPage.tsx`, `index.tsx`, `LimbsPage.tsx`, `MainPage.tsx`, `QuirksPage.tsx`, `SpeciesPage.tsx`
- `tgui/packages/tgui/interfaces/PreferencesMenu/preferences/features/fallback_nova.tsx`: inputs for preferences with no TSX entry
- `tgui/packages/tgui/interfaces/PreferencesMenu/types.ts`
- `tgui/packages/tgui/styles/interfaces/PreferencesMenu.scss`

### Credits:

- NovaSector maintainers
