import type { BooleanLike } from 'tgui-core/react';

import type { sendAct } from '../../events/act';
import type {
  LoadoutCategory,
  LoadoutList,
  typePath,
} from './CharacterPreferences/loadout/base';
import type { Gender } from './preferences/gender';

export enum Food {
  Alcohol = 'ALCOHOL',
  Breakfast = 'BREAKFAST',
  Bugs = 'BUGS',
  Bloody = 'BLOODY', // NOVA EDIT ADDITION - Hemophage Food
  Cloth = 'CLOTH',
  Dairy = 'DAIRY',
  Fried = 'FRIED',
  Fruit = 'FRUIT',
  Gore = 'GORE',
  Grain = 'GRAIN',
  Gross = 'GROSS',
  Junkfood = 'JUNKFOOD',
  Meat = 'MEAT',
  Nuts = 'NUTS',
  Oranges = 'ORANGES',
  Pineapple = 'PINEAPPLE',
  Raw = 'RAW',
  Seafood = 'SEAFOOD',
  Stone = 'STONE',
  Sugar = 'SUGAR',
  Toxic = 'TOXIC',
  Vegetables = 'VEGETABLES',
  Egg = 'EGG',
}

export enum JobPriority {
  Low = 1,
  Medium = 2,
  High = 3,
}

type JobPreference = {
  job: string;
  priority: JobPriority | null;
  assigned_profile_slot: number | null;
};

export type Name = {
  can_randomize: BooleanLike;
  explanation: string;
  group: string;
  prefixes?: string[]; // NOVA EDIT ADDITION - Drone Prefixes
};

export type Species = {
  name: string;
  desc: string;
  lore: string[];
  icon: string;

  use_skintones: BooleanLike;
  sexes: BooleanLike;

  enabled_features: string[];

  nova_stars_only: boolean; // NOVA EDIT - Nova star quirks
  unlisted?: BooleanLike; // NOVA EDIT ADDITION - Loadable, but only listed for characters who already have it

  perks: {
    positive: Perk[];
    negative: Perk[];
    neutral: Perk[];
  };

  diet?: {
    liked_food: Food[];
    disliked_food: Food[];
    toxic_food: Food[];
  };
};

export type Perk = {
  ui_icon: string;
  name: string;
  description: string;
};

export type Department = {
  head?: string;
  color?: string;
};

export type Job = {
  description: string;
  department: string;
  // NOVA EDIT
  nova_star?: boolean;
  alt_titles?: string[];
  // NOVA EDIT END
};

export type Quirk = {
  description: string;
  icon: string;
  name: string;
  value: number;
  customizable: boolean;
  customization_options?: string[];
  nova_stars_only: boolean; // NOVA EDIT ADDITION - Nova star quirks
  erp_quirk: boolean; // NOVA EDIT ADDITION - Purple ERP quirks
  heritage_quirk: boolean; // NOVA EDIT ADDITION - Heritage quirks
};

// NOVA EDIT ADDITION START
export type Language = {
  description: string;
  name: string;
  icon: string;
  speaking: boolean;
};

export type Marking = {
  name: string;
  color: string;
  marking_id: string;
  emissive: boolean;
};

// Augment data types (from get_constant_data)

/** One selectable augment option which models /datum/augment_item */
export type AugmentItem = {
  path: string | null;
  name: string;
  cost: number;
  extra_info: string;
  has_digi: BooleanLike;
  allows_styles: BooleanLike;
  allows_implants: BooleanLike;
  species_blacklist: Record<string, number> | null;
  species_whitelist: Record<string, number> | null;
  ckey_whitelist: string[] | null;
};

/** One marking option with optional species restriction */
export type MarkingChoice = {
  name: string;
  recommended_species: string | null;
};

/** One preset with optional species restriction */
export type MarkingPreset = {
  name: string;
  recommended_species: string | null;
};

/** Models /datum/robotic_style */
export type RoboticStyle = {
  name: string;
  supported_slots: number; // Bitflag
  has_digi: BooleanLike;
};

export type AugmentSlot = {
  slot: string;
  body_zone?: string;
  slot_flag?: number;
  is_bodypart: boolean;
  icon?: string;
  aug_options: AugmentItem[];
  has_implant?: boolean;
  implant_options?: AugmentItem[] | null;
};

// NOVA EDIT ADDITION END
export type QuirkInfo = {
  max_positive_quirks: number;
  quirk_info: Record<string, Quirk>;
  quirk_blacklist: string[][];
  points_enabled: boolean;
};

export type Personality = {
  name: string;
  description: string;
  pos_gameplay_description: string | null;
  neg_gameplay_description: string | null;
  neut_gameplay_description: string | null;
  path: typePath;
  groups: string[] | null;
};

export enum RandomSetting {
  AntagOnly = 1,
  Disabled = 2,
  Enabled = 3,
}

export enum JoblessRole {
  BeOverflow = 1,
  BeRandomJob = 2,
  ReturnToLobby = 3,
}

export enum GamePreferencesSelectedPage {
  Settings,
  Keybindings,
}

export const createSetPreference =
  (act: typeof sendAct, preference: string) => (value: unknown) => {
    act('set_preference', {
      preference,
      value,
    });
  };

export enum PrefsWindow {
  Character = 0,
  Game = 1,
  Keybindings = 2,
}

export type CharacterPreferencesData = {

  clothing: Record<string, string>;
  features: Record<string, string>;
  game_preferences: Record<string, unknown>;
  non_contextual: {
    random_body: RandomSetting;
    [otherKey: string]: unknown;
  };
  secondary_features: Record<string, unknown>;
  supplemental_features: Record<string, unknown>;
  manually_rendered_features: Record<string, string>;

  names: Record<string, string>;
  vocals: Record<string, string>; // NOVA EDIT ADDITION
  erp: Record<string, unknown>; // NOVA EDIT ADDITION

  misc: {
    gender: Gender;
    joblessrole: JoblessRole;
    species: string;
    loadout_lists: LoadoutList; // NOVA EDIT CHANGE - Multiple loadout presets
    job_clothes: BooleanLike;
    loadout_index: string; // NOVA EDIT ADDITION: Multiple loadout presets
    background_state: string; // NOVA EDIT ADDITION: Swappable character editor backgrounds
  };

  randomization: Record<string, RandomSetting>;
};

export type PreferencesMenuData = {
  character_preview_view: string;
  character_profiles: (string | null)[];

  character_preferences: CharacterPreferencesData;

  content_unlocked: BooleanLike;

  job_bans?: string[];
  job_days_left?: Record<string, number>;
  job_required_experience?: Record<
    string,
    {
      experience_type: string;
      required_playtime: number;
    }
  >;
  job_preferences: JobPreference[];

  // NOVA EDIT ADDITION START
  preview_options: string[];
  preview_selection: string;
  show_quirk_items: BooleanLike;

  erp_pref: BooleanLike;
  erp_belly_pref: BooleanLike;

  job_alt_titles: Record<string, string>;

  markings: Record<string, Marking[]>;
  augments: Record<string, string>;
  augment_styles: Record<string, string>;

  allow_mismatched_parts: BooleanLike;
  /** Species id augments are checked against: a custom species character's preset species. */
  augment_species?: string;
  digi_legs: BooleanLike;
  taur_legs: BooleanLike;

  body_builder?: BodyBuilderData;

  selected_languages: Language[];
  unselected_languages: Language[];
  total_language_points: number;
  quirk_points_enabled: number;
  quirks_balance: number;
  positive_quirk_count: number;
  species_restricted_jobs?: string[];
  ckey: string;
  is_donator: BooleanLike;
  is_nova_star: BooleanLike;

  // NOVA EDIT ADDITION END
  keybindings: Record<string, string[]>;
  overflow_role: string;
  default_quirk_balance: number;
  selected_quirks: string[];
  selected_personalities: typePath[] | null;
  max_personalities: number;
  species_disallowed_quirks: string[];

  antag_bans?: string[];
  antag_days_left?: Record<string, number>;
  selected_antags: string[];

  active_slot: number;
  name_to_use: string;

  window: PrefsWindow;
};

export type ServerData = {
  jobs: {
    departments: Record<string, Department>;
    jobs: Record<string, Job>;
    jobs_sorted: string[];
  };
  names: {
    types: Record<string, Name>;
  };
  quirks: QuirkInfo;
  personality: {
    personalities: Personality[];
    personality_incompatibilities: Record<string, string[]>;
  };
  random: {
    randomizable: string[];
  };
  loadout: {
    loadout_tabs: LoadoutCategory[];
  };
  species: Record<string, Species>;
  // NOVA EDIT ADDITION START
  background_state: { choices: string[] };
  limbs_and_markings?: {
    robotic_styles: RoboticStyle[];
    augment_items: AugmentSlot[];
    marking_choices: Record<string, MarkingChoice[]>;
    marking_presets: MarkingPreset[];
  };
  body_builder?: {
    zones: BodyBuilderZone[];
    presets: BodyBuilderPreset[];
    heritage: BodyBuilderHeritage[];
    /** Augment paths that the limb pickers already offer */
    species_limb_augments: string[];
  };
  // NOVA EDIT ADDITION END
  [otherKey: string]: unknown;
};

// NOVA EDIT ADDITION START - Body Builder
export type BodyBuilderLimbStyle = {
  name: string;
  brute: number;
  burn: number;
  supports_digi: BooleanLike;
};

export type BodyBuilderZone = {
  zone: string;
  name: string;
  savefile_key: string;
  styles: BodyBuilderLimbStyle[];
};

export type BodyBuilderPreset = {
  id: string;
  name: string;
  frame_locked: BooleanLike;
};

export type BodyBuilderHeritage = {
  name: string;
  /** The quirk's key in quirk_info and selected_quirks */
  key: string;
  category: 'Diet' | 'Biology';
};

export type BodyBuilderFoodTastes = {
  liked: string[];
  disliked: string[];
  toxic: string[];
  source: string;
  /** Set when custom food preferences are on but break the rules, so the tongue's are used. */
  warning?: string;
};

export type BodyBuilderData = {
  enabled: BooleanLike;
  is_custom?: BooleanLike;
  custom_species_id?: string;
  limb_styles?: Record<string, string>;
  digitigrade?: BooleanLike;
  uses_skin_tone?: BooleanLike;
  preset?: string;
  frame_broken?: BooleanLike;
  heritage_quirks?: string[];
  custom_food?: BooleanLike;
  food_allowed?: BooleanLike;
  food_tastes?: BodyBuilderFoodTastes;
};
// NOVA EDIT ADDITION END
