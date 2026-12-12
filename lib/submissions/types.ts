export type FormState = {
  status: "idle" | "success" | "error";
  message: string | null;
  fieldErrors: Record<string, string>;
  // What the user typed, so a failed submission does not wipe the form.
  values: Record<string, string>;
  // Optional follow-up link shown with a success message.
  link?: { href: string; label: string } | null;
};

export const initialFormState: FormState = {
  status: "idle",
  message: null,
  fieldErrors: {},
  values: {},
};
