import type { Metadata } from "next";
import Link from "next/link";
import { Suspense } from "react";
import { cardClass, eyebrowClass } from "@/app/auth/styles";
import { suggestTechnique } from "@/app/submissions/actions";
import SubmissionForm, {
  type FieldGroup,
} from "@/components/submissions/submission-form";
import { requireUser } from "@/lib/auth/profile";
import { createClient } from "@/lib/supabase/server";

export const metadata: Metadata = {
  title: "Suggest a technique",
};

type Area = { name: string; slug: string; display_order: number };
type PositionRef = { id: string; name: string; slug: string };

type PositionRow = {
  areas: Area | Area[];
  positions: PositionRef | PositionRef[];
};

function one<T>(value: T | T[]): T {
  return Array.isArray(value) ? value[0] : value;
}

function firstValue(value: string | string[] | undefined) {
  return Array.isArray(value) ? value[0] : value;
}

async function getPositionOptions() {
  const supabase = await createClient();

  const { data, error } = await supabase
    .from("position_areas")
    .select(
      `
      areas!inner (
        name,
        slug,
        display_order
      ),
      positions!position_areas_position_id_fkey!inner (
        id,
        name,
        slug
      )
    `,
    )
    .eq("is_primary", true);

  if (error) {
    throw new Error(`Failed to load positions: ${error.message}`);
  }

  const rows = (data as unknown as PositionRow[]).map((row) => ({
    area: one(row.areas),
    position: one(row.positions),
  }));

  rows.sort(
    (a, b) =>
      a.area.display_order - b.area.display_order ||
      a.position.name.localeCompare(b.position.name),
  );

  const groups = new Map<string, FieldGroup>();
  const slugToId = new Map<string, string>();

  for (const { area, position } of rows) {
    const group = groups.get(area.slug) ?? { label: area.name, options: [] };

    group.options.push({ value: position.id, label: position.name });
    groups.set(area.slug, group);
    slugToId.set(position.slug, position.id);
  }

  return { groups: [...groups.values()], slugToId };
}

async function SubmitTechniqueContent({
  searchParams,
}: {
  searchParams: PageProps<"/submit/technique">["searchParams"];
}) {
  const params = await searchParams;
  const positionSlug = firstValue(params.position) ?? "";

  const nextPath = positionSlug
    ? `/submit/technique?position=${encodeURIComponent(positionSlug)}`
    : "/submit/technique";

  const profile = await requireUser(nextPath);

  if (profile.is_banned) {
    return (
      <div className={`${cardClass} mt-8`}>
        <p className="text-zinc-400">
          Your account is restricted, so you cannot send submissions.
        </p>
      </div>
    );
  }

  const { groups, slugToId } = await getPositionOptions();

  return (
    <div className={`${cardClass} mt-8`}>
      <SubmissionForm
        action={suggestTechnique}
        submitLabel="Send suggestion"
        fields={[
          {
            kind: "text",
            name: "title",
            label: "Technique name",
            required: true,
            placeholder: "For example: Hip bump sweep",
            maxLength: 200,
          },
          {
            kind: "select",
            name: "position_id",
            label: "Where does it start?",
            emptyLabel: "I am not sure",
            groups,
            defaultValue: slugToId.get(positionSlug) ?? "",
            help: "The position the person doing the technique starts from.",
          },
          {
            kind: "url",
            name: "youtube_url",
            label: "YouTube link (optional)",
            placeholder: "https://www.youtube.com/watch?v=...",
            maxLength: 500,
          },
          {
            kind: "textarea",
            name: "message",
            label: "Notes (optional)",
            rows: 4,
            maxLength: 2000,
            help: "Grips, variations, or anything else the reviewer should know.",
          },
        ]}
      />
    </div>
  );
}

export default function SubmitTechniquePage(
  props: PageProps<"/submit/technique">,
) {
  return (
    <main className="flex-1 bg-zinc-950 text-white">
      <div className="mx-auto w-full max-w-2xl px-5 py-10 sm:px-8 sm:py-16">
        <Link
          href="/"
          className="text-sm font-medium text-zinc-400 transition hover:text-emerald-400"
        >
          ← Explore
        </Link>

        <header className="mt-8">
          <p className={eyebrowClass}>Contribute</p>
          <h1 className="text-4xl font-bold tracking-tight">
            Suggest a technique
          </h1>
          <p className="mt-3 text-zinc-400">
            Know a technique that is missing? Tell us where it starts and, if
            you have one, link a good video. A reviewer checks every
            suggestion before it appears.
          </p>
        </header>

        <Suspense fallback={<div className="mt-8 h-96" />}>
          <SubmitTechniqueContent searchParams={props.searchParams} />
        </Suspense>
      </div>
    </main>
  );
}
