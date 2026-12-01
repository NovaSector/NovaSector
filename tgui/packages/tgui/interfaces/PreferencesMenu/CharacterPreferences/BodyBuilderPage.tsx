// THIS IS A NOVA SECTOR UI FILE
import { type ReactNode, useMemo, useState } from 'react';
import { useBackend } from 'tgui/backend';
import {
  Box,
  Button,
  Divider,
  Dropdown,
  Icon,
  Input,
  NoticeBox,
  Section,
  Stack,
  Tabs,
} from 'tgui-core/components';
import { classes } from 'tgui-core/react';

import { CharacterPreview } from '../../common/CharacterPreview';
import { SideDropdown } from '../components/SideDropdown';
import type { FeatureChoicedServerData } from '../preferences/features/base';
import type {
  BodyBuilderHeritage,
  BodyBuilderLimbStyle,
  BodyBuilderZone,
  PreferencesMenuData,
} from '../types';
import { createSetPreference, RandomSetting } from '../types';
import { useRandomToggleState } from '../useRandomToggleState';
import { useServerPrefs } from '../useServerPrefs';
import { DeleteCharacterPopup } from './DeleteCharacterPopup';
import {
  AugmentsTab,
  BodypartAugmentSection,
  type BodypartData,
  buildAugmentColumns,
  LimbsPage,
} from './LimbsPage';
import {
  CharacterControls,
  createSetRandomization,
  getRandomization,
  MainFeature,
  PreferenceList,
} from './MainPage';
import { MultiNameInput, NameInput } from './names';
import { VocalsInput, VoiceInput } from './vocals';

/** Opens the Character tab's popups and pages, which have to live at the page root to not be cut off. */
type CharacterPopups = {
  openSpecies: () => void;
  openNames: () => void;
  openVocals: () => void;
  openDelete: () => void;
  /** Whether a popup is open so we can hide the preview. */
  anyOpen: boolean;
};

enum BuilderTab {
  Body = 'Body',
  Appearance = 'Appearance',
  Markings = 'Markings',
  Organs = 'Organs & Implants',
  Heritage = 'Heritage',
  Profile = 'Profile',
  ERP = 'ERP',
}

// The preview faces the camera, so the character's right side is on the left of the screen.
const LEFT_COLUMN_ZONES = ['head', 'r_arm', 'r_leg'];
const RIGHT_COLUMN_ZONES = ['chest', 'l_arm', 'l_leg'];

function limbStats(style: BodyBuilderLimbStyle): string | null {
  const stats: string[] = [];
  if (style.brute !== 1) stats.push(`Brute x${style.brute}`);
  if (style.burn !== 1) stats.push(`Burn x${style.burn}`);
  return stats.length ? stats.join(', ') : null;
}

/**
 * The Augments+ controls for one zone, leaving out the organic limbs that the limb picker already offers.
 * One picked on the Augments+ tab stays in the list, so it can be seen and cleared.
 */
function withoutSpeciesLimbs(
  limb: BodypartData,
  speciesLimbAugments: string[],
): BodypartData {
  return {
    ...limb,
    aug_options: limb.aug_options.filter(
      (aug) =>
        !aug.path ||
        aug.path === limb.selectedAug?.path ||
        !speciesLimbAugments.includes(aug.path),
    ),
  };
}

function ZoneCard(props: {
  zone: BodyBuilderZone;
  selected: string;
  digitigrade: boolean;
  augments: BodypartData | undefined;
  /** Other species keep their own limbs, so they only get the Augments+ controls. */
  isCustom: boolean;
}) {
  const { act } = useBackend<PreferencesMenuData>();
  const speciesLimbAugments =
    useServerPrefs()?.body_builder?.species_limb_augments ?? [];
  const { zone, selected, digitigrade, augments, isCustom } = props;

  if (!isCustom) {
    return (
      <Section title={zone.name}>
        {augments ? (
          <BodypartAugmentSection bare limb={augments} />
        ) : (
          <Box color="label">Nothing to change here for this species.</Box>
        )}
      </Section>
    );
  }

  const current = zone.styles.find((style) => style.name === selected);
  const stats = current && limbStats(current);
  const replacedBy = augments?.selectedAug?.path
    ? augments.selectedAug
    : undefined;
  const replacedBySpeciesLimb =
    !!replacedBy?.path && speciesLimbAugments.includes(replacedBy.path);

  return (
    <Section title={zone.name}>
      <Box>Limb:</Box>
      <Dropdown
        width="100%"
        selected={selected}
        // A search input shows displayText rather than the selected option
        displayText={selected}
        options={zone.styles.map((style) => {
          const optionStats = limbStats(style);
          return {
            value: style.name,
            displayText: optionStats
              ? `${style.name} (${optionStats})`
              : style.name,
          };
        })}
        searchInput
        styledInput
        onSelected={(value) =>
          act('set_preference', { preference: zone.savefile_key, value })
        }
      />
      <Box mt={0.5} color="label">
        {stats || 'No stat changes'}
      </Box>
      {digitigrade && current && !current.supports_digi && (
        <Box mt={0.5} color="average">
          No digitigrade version, using normal legs.
        </Box>
      )}
      {replacedBy && (
        <Box mt={0.5} color="average">
          {replacedBySpeciesLimb
            ? 'Replaced by augmentation.'
            : `Replaced by ${replacedBy.name}.`}
        </Box>
      )}
      {augments && (
        <>
          <Divider />
          <BodypartAugmentSection
            bare
            limb={withoutSpeciesLimbs(augments, speciesLimbAugments)}
          />
        </>
      )}
    </Section>
  );
}

/** The list replaces the preview because the native map draws over dropdowns. */
function PresetPicker(props: {
  listOpen: boolean;
  setListOpen: (open: boolean) => void;
}) {
  const { data } = useBackend<PreferencesMenuData>();
  const presets = useServerPrefs()?.body_builder?.presets ?? [];
  const builder = data.body_builder;
  const selected = presets.find((preset) => preset.id === builder?.preset);

  return (
    <Section title="Preset">
      <Button
        fluid
        icon={props.listOpen ? 'chevron-up' : 'chevron-down'}
        iconPosition="right"
        selected={props.listOpen}
        onClick={() => props.setListOpen(!props.listOpen)}
      >
        {selected?.name ?? 'No preset'}
      </Button>
      <Box mt={0.5} color="label">
        Replaces your limbs, mutant parts, languages and heritage.
      </Box>
      {!!builder?.frame_broken && (
        <Box mt={0.5} color="average">
          {selected?.name} needs all six of its limbs, so you don&apos;t count
          as one right now.
        </Box>
      )}
    </Section>
  );
}

function PresetList(props: { close: () => void }) {
  const { act, data } = useBackend<PreferencesMenuData>();
  const presets = useServerPrefs()?.body_builder?.presets ?? [];
  const current = data.body_builder?.preset ?? 'none';
  const [search, setSearch] = useState('');
  const options = [
    { id: 'none', name: 'No preset' },
    ...presets.map((preset) => ({ id: preset.id, name: preset.name })),
  ].filter((option) =>
    option.name.toLowerCase().includes(search.toLowerCase()),
  );

  return (
    <Section
      fill
      scrollable
      title="Choose a preset"
      buttons={
        <Button icon="times" onClick={props.close}>
          Cancel
        </Button>
      }
    >
      <Input
        fluid
        placeholder="Search..."
        value={search}
        onChange={setSearch}
        mb={0.5}
      />
      {options.map((option) => (
        <Button
          key={option.id}
          fluid
          selected={option.id === current}
          onClick={() => {
            act('body_builder_set_preset', { preset: option.id });
            props.close();
          }}
        >
          {option.name}
        </Button>
      ))}
    </Section>
  );
}

function BodyOptions() {
  const { act, data } = useBackend<PreferencesMenuData>();
  const builder = data.body_builder;
  if (!builder) return null;

  return (
    <Section title="Body">
      <Button.Checkbox
        fluid
        checked={!!builder.digitigrade}
        onClick={() =>
          act('set_preference', {
            preference: 'digitigrade_legs',
            value: builder.digitigrade ? 'Normal Legs' : 'Digitigrade Legs',
          })
        }
      >
        Digitigrade legs
      </Button.Checkbox>
      <Button.Checkbox
        fluid
        checked={!!builder.uses_skin_tone}
        tooltip="Off uses your mutant colors instead. Both are set on the Character tab."
        onClick={() =>
          act('set_preference', {
            preference: 'skin_tone_toggle',
            value: !builder.uses_skin_tone,
          })
        }
      >
        Use skin tone
      </Button.Checkbox>
      {!!data.quirk_points_enabled && (
        <Box mt={0.5} color="label">
          Quirk points left: {-data.quirks_balance}
        </Box>
      )}
    </Section>
  );
}

function PreviewPanel(props: { popups: CharacterPopups }) {
  const { act, data } = useBackend<PreferencesMenuData>();
  const serverData = useServerPrefs();
  const { popups } = props;
  const speciesData =
    serverData?.species[data.character_preferences.misc.species];

  return (
    <Section fill>
      <Stack vertical fill>
        <Stack.Item align="center">
          <CharacterControls
            gender={data.character_preferences.misc.gender}
            handleOpenSpecies={popups.openSpecies}
            handleRotate={(backwards) => act('rotate', { backwards })}
            setGender={createSetPreference(act, 'gender')}
            showGender={speciesData ? !!speciesData.sexes : true}
            canDeleteCharacter={
              Object.values(data.character_profiles).filter((name) => !!name)
                .length > 1
            }
            handleDeleteCharacter={popups.openDelete}
          />
        </Stack.Item>
        {/* Only the space the controls leave. The native map draws over anything it overlaps. */}
        <Stack.Item grow basis={0} align="center">
          {!popups.anyOpen && (
            <CharacterPreview
              id={data.character_preview_view}
              height="100%"
              width="280px"
            />
          )}
        </Stack.Item>
        <Stack.Item position="relative">
          <Stack>
            <Stack.Item>
              <Button
                icon="glasses"
                selected={!!data.show_quirk_items}
                tooltip="Show Quirk Items"
                tooltipPosition="bottom-start"
                onClick={() => act('toggle_quirk_items')}
              />
            </Stack.Item>
            <Stack.Item grow basis={0}>
              <SideDropdown
                width="100%"
                selected={data.preview_selection}
                options={data.preview_options}
                onSelected={(value) =>
                  act('update_preview', { updated_preview: value })
                }
              />
            </Stack.Item>
          </Stack>
        </Stack.Item>
        <Stack.Item position="relative">
          <SideDropdown
            width="100%"
            selected={data.character_preferences.misc.background_state}
            options={serverData?.background_state.choices || []}
            onSelected={(value) =>
              act('update_background', { new_background: value })
            }
          />
        </Stack.Item>
        <Stack.Item position="relative">
          <NameInput
            name={data.character_preferences.names[data.name_to_use]}
            handleUpdateName={createSetPreference(act, data.name_to_use)}
            openMultiNameInput={popups.openNames}
          />
        </Stack.Item>
        <Stack.Item position="relative">
          <VoiceInput openVocalsInput={popups.openVocals} />
        </Stack.Item>
      </Stack>
    </Section>
  );
}

/** The order of the big buttons. Anything not listed goes after these, in the server's order. */
const MAIN_FEATURE_ORDER = [
  'backpack',
  'jumpsuit_style',
  'hairstyle_name',
  'feature_pod_hair',
  'facial_style_name',
  'undershirt',
  'bra',
  'underwear',
  'socks',
];

function mainFeatureRank(featureKey: string) {
  const rank = MAIN_FEATURE_ORDER.indexOf(featureKey);
  return rank === -1 ? MAIN_FEATURE_ORDER.length : rank;
}

function MainFeatures() {
  const { act, data } = useBackend<PreferencesMenuData>();
  const serverData = useServerPrefs();
  const [randomToggleEnabled] = useRandomToggleState();
  const mainFeatures = [
    ...Object.entries(data.character_preferences.clothing ?? {}),
    ...Object.entries(data.character_preferences.features ?? {}),
  ].sort(([keyA], [keyB]) => mainFeatureRank(keyA) - mainFeatureRank(keyB));
  const randomBodyEnabled =
    data.character_preferences.non_contextual.random_body !==
      RandomSetting.Disabled || randomToggleEnabled;
  const randomizations = getRandomization(
    Object.fromEntries(mainFeatures),
    serverData,
    randomBodyEnabled,
  );

  return (
    <Stack fill vertical wrap>
      {mainFeatures.map(([featureKey, value]) => {
        const catalog = serverData?.[featureKey] as
          | (FeatureChoicedServerData & { name: string })
          | undefined;
        return (
          <Stack.Item key={featureKey}>
            {!catalog ? (
              <Button height={4} width={4} disabled />
            ) : (
              <MainFeature
                catalog={catalog}
                currentValue={value}
                handleSelect={createSetPreference(act, featureKey)}
                randomization={randomizations[featureKey]}
                setRandomization={createSetRandomization(featureKey)}
              />
            )}
          </Stack.Item>
        );
      })}
    </Stack>
  );
}

function BodyTab(props: { popups: CharacterPopups }) {
  const [presetListOpen, setPresetListOpen] = useState(false);
  const { data } = useBackend<PreferencesMenuData>();
  const serverPrefs = useServerPrefs();
  const zones = serverPrefs?.body_builder?.zones ?? [];
  const builder = data.body_builder;
  const limbsData = serverPrefs?.limbs_and_markings;
  const columns = useMemo(
    () => buildAugmentColumns(limbsData, data),
    [limbsData, data],
  );
  const augmentLimbs = columns
    ? [...columns.left, ...columns.center, ...columns.right]
    : [];

  const renderZones = (zoneIds: string[]) =>
    zoneIds.map((zoneId) => {
      const zone = zones.find((entry) => entry.zone === zoneId);
      if (!zone) return null;
      return (
        <ZoneCard
          key={zoneId}
          zone={zone}
          selected={builder?.limb_styles?.[zone.savefile_key] ?? 'Human'}
          digitigrade={!!builder?.digitigrade}
          augments={augmentLimbs.find((limb) => limb.body_zone === zoneId)}
          isCustom={!!builder?.is_custom}
        />
      );
    });

  return (
    <Stack fill>
      <Stack.Item grow basis={0}>
        <Section fill scrollable>
          {renderZones(LEFT_COLUMN_ZONES)}
        </Section>
      </Stack.Item>
      {/* Fixed width so the native preview map anchors correctly */}
      <Stack.Item width="300px">
        <Stack vertical fill>
          <Stack.Item>
            <PresetPicker
              listOpen={presetListOpen}
              setListOpen={setPresetListOpen}
            />
          </Stack.Item>
          <Stack.Item
            grow
            basis={0}
            style={{ overflow: 'hidden', position: 'relative' }}
          >
            {/* The list replaces the preview while open; removing the preview takes its native map away too */}
            {presetListOpen ? (
              <PresetList close={() => setPresetListOpen(false)} />
            ) : (
              <PreviewPanel popups={props.popups} />
            )}
          </Stack.Item>
          <Stack.Item height="25%">
            <Section fill scrollable>
              <BodyOptions />
            </Section>
          </Stack.Item>
        </Stack>
      </Stack.Item>
      <Stack.Item grow basis={0}>
        <Section fill scrollable>
          {renderZones(RIGHT_COLUMN_ZONES)}
        </Section>
      </Stack.Item>
    </Stack>
  );
}

/**
 * A list of the Character tab's preferences, as its "Character Profile" and ERP pages show them.
 * Profile is flavor text, age, records and the like; with random bodies it also gets the random species choice.
 */
function PreferencesListTab(props: { page: 'profile' | 'erp' }) {
  const { data } = useBackend<PreferencesMenuData>();
  const serverData = useServerPrefs();
  const [randomToggleEnabled] = useRandomToggleState();
  const randomBodyEnabled =
    data.character_preferences.non_contextual.random_body !==
      RandomSetting.Disabled || randomToggleEnabled;

  let preferences: Record<string, unknown>;
  if (props.page === 'erp') {
    preferences = { ...data.character_preferences.erp };
  } else {
    preferences = { ...data.character_preferences.non_contextual };
    // Picked on the Heritage tab, with the rest of the body's biology
    delete preferences.blood_type;
    // The same as the Character tab: random_name needs the random toggle, which the server can't see
    if (randomBodyEnabled) {
      preferences.random_species =
        data.character_preferences.randomization.species;
    } else {
      delete preferences.random_name;
    }
  }

  return (
    <Stack fill vertical>
      <PreferenceList
        preferences={preferences}
        randomizations={getRandomization(
          preferences,
          serverData,
          randomBodyEnabled,
        )}
        maxHeight="100%"
      />
    </Stack>
  );
}

function AppearanceTab(props: { popups: CharacterPopups }) {
  const { data } = useBackend<PreferencesMenuData>();
  const serverData = useServerPrefs();
  const [randomToggleEnabled] = useRandomToggleState();
  const preferences = data.character_preferences.secondary_features || {};
  const randomBodyEnabled =
    data.character_preferences.non_contextual.random_body !==
      RandomSetting.Disabled || randomToggleEnabled;

  return (
    <Stack fill>
      {/* Fixed width so the native preview map anchors correctly */}
      <Stack.Item width="300px">
        <Stack vertical fill>
          {/* basis 0, or the preview sizes itself from its own height and stretches past the page */}
          <Stack.Item
            grow
            basis={0}
            style={{ overflow: 'hidden', position: 'relative' }}
          >
            <PreviewPanel popups={props.popups} />
          </Stack.Item>
        </Stack>
      </Stack.Item>
      <Stack.Item>
        <MainFeatures />
      </Stack.Item>
      <Stack.Item grow basis={0}>
        <Stack vertical fill>
          <PreferenceList
            preferences={preferences}
            randomizations={getRandomization(
              preferences,
              serverData,
              randomBodyEnabled,
            )}
            maxHeight="100%"
          />
        </Stack>
      </Stack.Item>
    </Stack>
  );
}

function HeritageColumn(props: {
  title: string;
  heritage: BodyBuilderHeritage[];
  children?: ReactNode;
}) {
  const { act, data } = useBackend<PreferencesMenuData>();
  const quirkData = useServerPrefs()?.quirks;
  const selectedKeys = data.selected_quirks ?? [];
  const quirkInfo = quirkData?.quirk_info ?? {};
  const selectedNames = selectedKeys.map((key) => quirkInfo[key]?.name);

  const reasonToNotAdd = (name: string): string | undefined => {
    for (const group of quirkData?.quirk_blacklist ?? []) {
      if (!group.includes(name)) continue;
      const conflict = group.find(
        (other) => other !== name && selectedNames.includes(other),
      );
      if (conflict) return `Conflicts with ${conflict}.`;
    }
    if (data.species_disallowed_quirks?.includes(name)) {
      return 'Only the Custom species can take heritage.';
    }
    return undefined;
  };

  return (
    <Section fill scrollable title={props.title}>
      {props.heritage.map((heritage) => {
        const info = quirkInfo[heritage.key];
        if (!info) return null;
        const isSelected = selectedKeys.includes(heritage.key);
        const reason = isSelected ? undefined : reasonToNotAdd(heritage.name);
        return (
          <Stack key={heritage.key} mb={0.5} align="center">
            <Stack.Item grow basis={0}>
              <Button.Checkbox
                fluid
                checked={isSelected}
                disabled={!!reason}
                tooltip={
                  reason ? `${info.description} ${reason}` : info.description
                }
                onClick={() =>
                  act(isSelected ? 'remove_quirk' : 'give_quirk', {
                    quirk: heritage.name,
                  })
                }
              >
                <Icon name={info.icon} mr={1} />
                {heritage.name}
              </Button.Checkbox>
            </Stack.Item>
            {reason && (
              // One line beside the checkbox, so a conflict doesn't push the list down. The tooltip has the whole reason.
              <Stack.Item
                grow
                basis={0}
                color="label"
                style={{
                  whiteSpace: 'nowrap',
                  overflow: 'hidden',
                  textOverflow: 'ellipsis',
                }}
              >
                {reason}
              </Stack.Item>
            )}
          </Stack>
        );
      })}
      {props.children}
    </Section>
  );
}

/** Custom food preferences: the player's own tastes, replacing those of the tongue their diet gives them. */
function CustomFoodPreferences() {
  const { act, data } = useBackend<PreferencesMenuData>();
  const builder = data.body_builder;
  const allowed = !!builder?.food_allowed;
  const enabled = !!builder?.custom_food;

  return (
    <>
      <Divider />
      <Stack align="center">
        <Stack.Item grow basis={0}>
          <Button.Checkbox
            fluid
            checked={enabled && allowed}
            disabled={!allowed}
            tooltip={
              allowed
                ? "Use your own likes, dislikes and toxic foods instead of your tongue's. Your diet still decides your tongue."
                : "Your species or heritage can't use food preferences."
            }
            onClick={() => act('body_builder_toggle_custom_food')}
          >
            <Icon name="drumstick-bite" mr={1} />
            Custom food preferences
          </Button.Checkbox>
        </Stack.Item>
        <Stack.Item>
          <Button
            icon="pen"
            disabled={!allowed}
            tooltip="Edit Food Preferences"
            onClick={() => act('open_food')}
          >
            Edit
          </Button>
        </Stack.Item>
      </Stack>
      {!allowed && (
        <Box mt={0.5} color="label">
          Your species or heritage can&apos;t use food preferences.
        </Box>
      )}
      <FoodTastes />
    </>
  );
}

const TASTE_ROWS = [
  { key: 'liked', label: 'Likes', color: 'good' },
  { key: 'disliked', label: 'Dislikes', color: 'average' },
  { key: 'toxic', label: 'Toxic', color: 'bad' },
] as const;

/** Only shown when nothing else sets the blood type. */
function BloodTypePicker() {
  const { act, data } = useBackend<PreferencesMenuData>();
  const serverData = useServerPrefs()?.blood_type as
    | FeatureChoicedServerData
    | undefined;
  const value = data.character_preferences.non_contextual?.blood_type as
    | string
    | undefined;
  const quirkInfo = useServerPrefs()?.quirks?.quirk_info;
  const hasUnusualBiochemistry = data.selected_quirks?.some(
    (quirkKey) => quirkInfo?.[quirkKey]?.name === 'Unusual Biochemistry',
  );

  return (
    <>
      <Divider />
      <Stack align="center">
        <Stack.Item grow>
          <Icon name="tint" mr={1} />
          Blood type
        </Stack.Item>
        <Stack.Item>
          {value === undefined || !serverData ? (
            <Box color="label">
              {hasUnusualBiochemistry
                ? 'Unusual Biochemistry - See Quirks and Personality.'
                : 'Decided by your biology'}
            </Box>
          ) : (
            <Dropdown
              width="8em"
              selected={value}
              options={serverData.choices}
              onSelected={(newValue) =>
                act('set_preference', {
                  preference: 'blood_type',
                  value: newValue,
                })
              }
            />
          )}
        </Stack.Item>
      </Stack>
    </>
  );
}

function FoodTastes() {
  const { data } = useBackend<PreferencesMenuData>();
  const tastes = data.body_builder?.food_tastes;
  if (!tastes) return null;

  return (
    <Box
      mt={1}
      p={1}
      style={{
        background: 'rgba(0, 0, 0, 0.33)',
        borderRadius: '4px',
      }}
    >
      {TASTE_ROWS.map((row) => (
        <Box key={row.key} mb={0.5}>
          <Box inline bold color={row.color} mr={1}>
            {row.label}:
          </Box>
          {tastes[row.key].length ? tastes[row.key].join(', ') : 'Nothing'}
        </Box>
      ))}
      <Box color="label" mt={0.5}>
        From {tastes.source}.
      </Box>
      {tastes.warning && (
        <Box color="average" mt={0.5}>
          {tastes.warning}
        </Box>
      )}
    </Box>
  );
}

const TYPING_BUBBLE_AUTOMATIC = 'Automatic';

/** The bubble shown while typing, each choice with a preview. "Automatic" leaves it to the body (a synth brain's robot bubble, etc). */
function TypingBubblePicker() {
  const { act, data } = useBackend<PreferencesMenuData>();
  const serverData = useServerPrefs()?.typing_bubble as
    | FeatureChoicedServerData
    | undefined;
  const selected =
    data.character_preferences.manually_rendered_features?.typing_bubble ??
    TYPING_BUBBLE_AUTOMATIC;
  if (!serverData) return null;

  return (
    <Section title="Typing Indicator">
      <Stack wrap>
        {serverData.choices.map((choice) => (
          <Stack.Item key={choice} mb={0.5}>
            <Button
              selected={choice === selected}
              tooltip={
                choice === TYPING_BUBBLE_AUTOMATIC
                  ? 'Whatever your body gives you, such as a robot bubble from a synthetic brain.'
                  : undefined
              }
              onClick={() =>
                act('set_preference', {
                  preference: 'typing_bubble',
                  value: choice,
                })
              }
            >
              <Stack align="center">
                <Stack.Item>
                  <Box
                    className={classes([
                      'preferences48x48',
                      serverData.icons?.[choice] ?? '',
                    ])}
                  />
                </Stack.Item>
                <Stack.Item>{choice}</Stack.Item>
              </Stack>
            </Button>
          </Stack.Item>
        ))}
      </Stack>
    </Section>
  );
}

function HeritageTab() {
  const heritage = useServerPrefs()?.body_builder?.heritage ?? [];

  return (
    <Stack fill vertical>
      <Stack.Item>
        <Box color="label">
          Heritage is the biology your character was born with: what they
          breathe, their blood and organs, and what they like to eat. It costs
          no quirk points. Heritage that uses the same organ can&apos;t be taken
          together.
        </Box>
      </Stack.Item>
      <Stack.Item grow>
        <Stack fill>
          <Stack.Item grow basis={0}>
            <HeritageColumn
              title="Biology"
              heritage={heritage.filter(
                (entry) => entry.category === 'Biology',
              )}
            >
              <BloodTypePicker />
            </HeritageColumn>
          </Stack.Item>
          <Stack.Item grow basis={0}>
            <HeritageColumn
              title="Diet"
              heritage={heritage.filter((entry) => entry.category === 'Diet')}
            >
              <CustomFoodPreferences />
            </HeritageColumn>
          </Stack.Item>
        </Stack>
      </Stack.Item>
      <Stack.Item>
        <TypingBubblePicker />
      </Stack.Item>
    </Stack>
  );
}

export function BodyBuilderPage(props: { openSpecies: () => void }) {
  const { act, data } = useBackend<PreferencesMenuData>();
  const zones = useServerPrefs()?.body_builder?.zones;
  const builder = data.body_builder;
  const [tab, setTab] = useState(BuilderTab.Body);
  const [namesOpen, setNamesOpen] = useState(false);
  const [vocalsOpen, setVocalsOpen] = useState(false);
  const [deleteOpen, setDeleteOpen] = useState(false);
  const popups: CharacterPopups = {
    openSpecies: props.openSpecies,
    openNames: () => setNamesOpen(true),
    openVocals: () => setVocalsOpen(true),
    openDelete: () => setDeleteOpen(true),
    anyOpen: namesOpen || vocalsOpen || deleteOpen,
  };

  if (!builder?.enabled || !zones) {
    return null;
  }

  const erpEnabled = !!data.erp_pref;
  let content;
  switch (tab) {
    case BuilderTab.Body:
      content = <BodyTab popups={popups} />;
      break;
    case BuilderTab.Appearance:
      content = <AppearanceTab popups={popups} />;
      break;
    case BuilderTab.Markings:
      content = <LimbsPage fixedTab={AugmentsTab.Markings} />;
      break;
    case BuilderTab.Organs:
      content = <LimbsPage fixedTab={AugmentsTab.InternalImplants} />;
      break;
    case BuilderTab.Heritage:
      content = <HeritageTab />;
      break;
    case BuilderTab.Profile:
      content = <PreferencesListTab page="profile" />;
      break;
    case BuilderTab.ERP:
      // Hidden from the tabs when ERP is off, but it could have been open when it was turned off
      content = erpEnabled ? (
        <PreferencesListTab page="erp" />
      ) : (
        <BodyTab popups={popups} />
      );
      break;
  }

  return (
    <Stack fill vertical>
      {namesOpen && (
        <MultiNameInput
          handleClose={() => setNamesOpen(false)}
          handleRandomizeName={(preference) =>
            act('randomize_name', { preference })
          }
          handleUpdateName={(nameType, value) =>
            act('set_preference', { preference: nameType, value })
          }
          names={data.character_preferences.names}
        />
      )}
      {vocalsOpen && (
        <VocalsInput
          handleClose={() => setVocalsOpen(false)}
          vocals={data.character_preferences.vocals}
        />
      )}
      {deleteOpen && (
        <DeleteCharacterPopup close={() => setDeleteOpen(false)} />
      )}
      {!builder.is_custom && (
        <Stack.Item>
          <NoticeBox info>
            <Stack align="center">
              <Stack.Item grow>
                Limbs and heritage only apply to the Custom species.
              </Stack.Item>
              <Stack.Item>
                <Button
                  onClick={() =>
                    act('set_preference', {
                      preference: 'species',
                      value: builder.custom_species_id,
                    })
                  }
                >
                  Switch to Custom
                </Button>
              </Stack.Item>
            </Stack>
          </NoticeBox>
        </Stack.Item>
      )}
      <Stack.Item>
        <Tabs fluid>
          {Object.values(BuilderTab)
            .filter((entry) => entry !== BuilderTab.ERP || erpEnabled)
            .map((entry) => (
              <Tabs.Tab
                key={entry}
                selected={tab === entry}
                onClick={() => setTab(entry)}
              >
                {entry}
              </Tabs.Tab>
            ))}
        </Tabs>
      </Stack.Item>
      {/* Stops long lists from stretching the page */}
      <Stack.Item grow basis={0} style={{ minHeight: 0 }}>
        {content}
      </Stack.Item>
    </Stack>
  );
}
