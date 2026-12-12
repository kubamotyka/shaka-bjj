// Allowed values mirror the CHECK constraints in the database.

export type Option = { value: string; label: string };

export const TECHNIQUE_TYPES: Option[] = [
  { value: "submission", label: "Submission" },
  { value: "sweep", label: "Sweep" },
  { value: "takedown", label: "Takedown" },
  { value: "pass", label: "Guard pass" },
  { value: "escape", label: "Escape" },
  { value: "reversal", label: "Reversal" },
  { value: "transition", label: "Transition" },
  { value: "control", label: "Control" },
  { value: "defense", label: "Defense" },
];

export const DIFFICULTIES: Option[] = [
  { value: "beginner", label: "Beginner" },
  { value: "intermediate", label: "Intermediate" },
  { value: "advanced", label: "Advanced" },
];

export const APPLICABILITIES: Option[] = [
  { value: "both", label: "Gi & No-Gi" },
  { value: "gi_only", label: "Gi only" },
  { value: "no_gi_only", label: "No-Gi only" },
  { value: "gi_focused", label: "Gi focused" },
  { value: "no_gi_focused", label: "No-Gi focused" },
];

export const PERSPECTIVES: Option[] = [
  { value: "bottom", label: "Bottom (the player underneath)" },
  { value: "top", label: "Top (the player on top)" },
  { value: "neutral", label: "Neutral (for example standing)" },
];

export function values(options: Option[]): string[] {
  return options.map((option) => option.value);
}
