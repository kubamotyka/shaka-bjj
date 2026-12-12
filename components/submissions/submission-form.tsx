"use client";

import Link from "next/link";
import { useActionState, useId, useState } from "react";
import {
  errorClass,
  inputClass,
  labelClass,
  successClass,
} from "@/app/auth/styles";
import { type FormState, initialFormState } from "@/lib/submissions/types";

export type FieldOption = { value: string; label: string };
export type FieldGroup = { label: string; options: FieldOption[] };

export type FieldDef =
  | {
      kind: "text" | "url";
      name: string;
      label: string;
      required?: boolean;
      placeholder?: string;
      maxLength?: number;
      help?: string;
    }
  | {
      kind: "textarea";
      name: string;
      label: string;
      required?: boolean;
      placeholder?: string;
      maxLength?: number;
      rows?: number;
      help?: string;
    }
  | {
      kind: "select";
      name: string;
      label: string;
      groups?: FieldGroup[];
      options?: FieldOption[];
      emptyLabel: string;
      // When required, the empty choice is only a prompt and cannot be picked.
      required?: boolean;
      defaultValue?: string;
      help?: string;
    }
  | {
      kind: "radio";
      name: string;
      label: string;
      options: FieldOption[];
      defaultValue: string;
    };

type SubmissionFormProps = {
  action: (previous: FormState, formData: FormData) => Promise<FormState>;
  fields: FieldDef[];
  hidden?: Record<string, string>;
  submitLabel: string;
  pendingLabel?: string;
  anotherLabel?: string;
};

const textareaClass =
  "min-h-28 w-full rounded-xl border border-zinc-800 bg-zinc-950 px-4 py-3 text-white outline-none transition placeholder:text-zinc-500 focus:border-emerald-500";

const selectClass = `${inputClass} [color-scheme:dark]`;

const submitClass =
  "h-11 rounded-xl bg-emerald-500 px-6 font-semibold text-zinc-950 transition hover:bg-emerald-400 disabled:cursor-not-allowed disabled:opacity-50";

export default function SubmissionForm(props: SubmissionFormProps) {
  const [round, setRound] = useState(0);

  // Changing the key mounts a fresh form, which is how "Send another" resets it.
  return (
    <FormBody
      key={round}
      {...props}
      onSendAnother={() => setRound((current) => current + 1)}
    />
  );
}

function FormBody({
  action,
  fields,
  hidden = {},
  submitLabel,
  pendingLabel = "Sending...",
  anotherLabel = "Send another",
  onSendAnother,
}: SubmissionFormProps & { onSendAnother: () => void }) {
  const [state, formAction, isPending] = useActionState(
    action,
    initialFormState,
  );
  const idPrefix = useId();

  if (state.status === "success") {
    return (
      <div className="space-y-4">
        <div role="status" className={successClass}>
          {state.message}
        </div>
        <div className="flex flex-wrap items-center gap-x-5 gap-y-2">
          {state.link && (
            <Link
              href={state.link.href}
              className="text-sm font-medium text-emerald-400 underline-offset-4 hover:underline"
            >
              {state.link.label}
            </Link>
          )}
          <button
            type="button"
            onClick={onSendAnother}
            className="text-sm font-medium text-zinc-400 transition hover:text-emerald-400"
          >
            {anotherLabel}
          </button>
        </div>
      </div>
    );
  }

  return (
    <form action={formAction} className="space-y-5">
      {Object.entries(hidden).map(([name, value]) => (
        <input key={name} type="hidden" name={name} value={value} />
      ))}

      {state.status === "error" && state.message && (
        <div role="alert" className={errorClass}>
          {state.message}
        </div>
      )}

      {fields.map((field) => (
        <Field
          key={field.name}
          field={field}
          id={`${idPrefix}-${field.name}`}
          value={state.values[field.name]}
          error={state.fieldErrors[field.name]}
        />
      ))}

      <button type="submit" disabled={isPending} className={submitClass}>
        {isPending ? pendingLabel : submitLabel}
      </button>
    </form>
  );
}

function Field({
  field,
  id,
  value,
  error,
}: {
  field: FieldDef;
  id: string;
  value: string | undefined;
  error: string | undefined;
}) {
  const describedBy = [
    error ? `${id}-error` : null,
    "help" in field && field.help ? `${id}-help` : null,
  ]
    .filter(Boolean)
    .join(" ");

  const common = {
    id,
    name: field.name,
    "aria-invalid": error ? true : undefined,
    "aria-describedby": describedBy || undefined,
  };

  if (field.kind === "radio") {
    const current = value ?? field.defaultValue;

    return (
      <fieldset>
        <legend className={labelClass}>{field.label}</legend>
        <div className="space-y-2">
          {field.options.map((option) => (
            <label
              key={option.value}
              className="flex cursor-pointer items-center gap-3 text-sm text-zinc-300"
            >
              <input
                type="radio"
                name={field.name}
                value={option.value}
                defaultChecked={current === option.value}
                className="h-4 w-4 accent-emerald-500"
              />
              {option.label}
            </label>
          ))}
        </div>
      </fieldset>
    );
  }

  return (
    <div>
      <label htmlFor={id} className={labelClass}>
        {field.label}
      </label>

      {field.kind === "textarea" ? (
        <textarea
          {...common}
          rows={field.rows ?? 4}
          required={field.required}
          maxLength={field.maxLength}
          placeholder={field.placeholder}
          defaultValue={value ?? ""}
          className={textareaClass}
        />
      ) : field.kind === "select" ? (
        <select
          {...common}
          required={field.required}
          defaultValue={value ?? field.defaultValue ?? ""}
          className={selectClass}
        >
          <option value="" disabled={field.required}>
            {field.emptyLabel}
          </option>
          {field.options?.map((option) => (
            <option key={option.value} value={option.value}>
              {option.label}
            </option>
          ))}
          {field.groups?.map((group) => (
            <optgroup key={group.label} label={group.label}>
              {group.options.map((option) => (
                <option key={option.value} value={option.value}>
                  {option.label}
                </option>
              ))}
            </optgroup>
          ))}
        </select>
      ) : (
        <input
          {...common}
          type="text"
          inputMode={field.kind === "url" ? "url" : undefined}
          autoCapitalize={field.kind === "url" ? "none" : undefined}
          autoCorrect={field.kind === "url" ? "off" : undefined}
          spellCheck={field.kind === "url" ? false : undefined}
          required={field.required}
          maxLength={field.maxLength}
          placeholder={field.placeholder}
          defaultValue={value ?? ""}
          className={inputClass}
        />
      )}

      {"help" in field && field.help && (
        <p id={`${id}-help`} className="mt-2 text-xs text-zinc-500">
          {field.help}
        </p>
      )}

      {error && (
        <p id={`${id}-error`} className="mt-2 text-sm text-red-300">
          {error}
        </p>
      )}
    </div>
  );
}
