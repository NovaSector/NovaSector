// THIS IS A NOVA SECTOR UI FILE
import {
  CheckboxInput,
  type Feature,
  FeatureColorInput,
  FeatureNumberInput,
  FeatureShortTextInput,
  FeatureTriColorInput,
} from './base';
import { FeatureDropdownInput } from './dropdowns';

/** "feature_lizard_snout" => "Lizard snout" */
function nameFromId(featureId: string): string {
  const words = featureId.replace(/^feature_/, '').replace(/_/g, ' ');
  return words.charAt(0).toUpperCase() + words.slice(1);
}

/** Picks an input for a preference that has no entry in `features`, from the shape of its value and server data. */
export function getFallbackFeature(
  featureId: string,
  value: unknown,
  serverData: unknown,
): Feature<any, any, any> | undefined {
  const data = (serverData ?? {}) as Record<string, unknown>;
  const name = nameFromId(featureId);

  if (Array.isArray(data.choices)) {
    return { name, component: FeatureDropdownInput };
  }
  if (typeof data.minimum === 'number') {
    return { name, component: FeatureNumberInput };
  }
  if (Array.isArray(value) && value.length === 3) {
    return { name, component: FeatureTriColorInput };
  }
  if (typeof value === 'string') {
    return {
      name,
      component: /^#[0-9a-f]{3,8}$/i.test(value)
        ? FeatureColorInput
        : FeatureShortTextInput,
    };
  }
  // Toggles have no server data, and are sent as 0 or 1
  if (typeof value === 'boolean' || value === 0 || value === 1) {
    return { name, component: CheckboxInput };
  }
  return undefined;
}
