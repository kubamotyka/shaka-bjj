import type { Metadata } from "next";
import Link from "next/link";
import { Suspense } from "react";
import { cardClass, eyebrowClass } from "@/app/auth/styles";
import { createTechnique } from "@/app/admin/actions";
import SubmissionForm from "@/components/submissions/submission-form";
import { requireStaff } from "@/lib/auth/profile";
import { getPositionOptions } from "@/lib/positions/options";
import {
  APPLICABILITIES,
  DIFFICULTIES,
  PERSPECTIVES,
  TECHNIQUE_TYPES,
} from "@/lib/techniques/options";

export const metadata: Metadata = {
  title: "Add a technique",
};

function firstValue(value: string | string[] | undefined) {
  return Array.isArray(value) ? value[0] : value;
}

async function AddTechniqueContent({
  searchParams,
}: {
  searchParams: PageProps<"/admin/techniques/new">["searchParams"];
}) {
  const params = await searchParams;
  const positionSlug = firstValue(params.position) ?? "";

  const nextPath = positionSlug
    ? `/admin/techniques/new?position=${encodeURIComponent(positionSlug)}`
    : "/admin/techniques/new";

  // Logged out: sent to log in. Logged in but not an admin: 404.
  await requireStaff(nextPath);

  const { groups, slugToId } = await getPositionOptions();

  return (
    <div className={`${cardClass} mt-8`}>
      <SubmissionForm
        action={createTechnique}
        submitLabel="Add technique"
        pendingLabel="Adding..."
        anotherLabel="Add another"
        fields={[
          {
            kind: "text",
            name: "name",
            label: "Technique name",
            required: true,
            placeholder: "For example: Hip bump sweep",
            maxLength: 200,
          },
          {
            kind: "select",
            name: "position_id",
            label: "Where does it start?",
            emptyLabel: "Choose a position",
            required: true,
            groups,
            defaultValue: slugToId.get(positionSlug) ?? "",
            help: "The position the technique is performed from.",
          },
          {
            kind: "select",
            name: "perspective",
            label: "Performed from",
            emptyLabel: "Choose one",
            required: true,
            options: PERSPECTIVES,
            help: "Which player does the technique: the one underneath, the one on top, or neither.",
          },
          {
            kind: "select",
            name: "technique_type",
            label: "Type",
            emptyLabel: "Choose a type",
            required: true,
            options: TECHNIQUE_TYPES,
          },
          {
            kind: "select",
            name: "difficulty",
            label: "Difficulty",
            emptyLabel: "Choose a difficulty",
            required: true,
            options: DIFFICULTIES,
            defaultValue: "beginner",
          },
          {
            kind: "select",
            name: "applicability",
            label: "Gi or No-Gi",
            emptyLabel: "Choose one",
            required: true,
            options: APPLICABILITIES,
            defaultValue: "both",
          },
          {
            kind: "textarea",
            name: "description",
            label: "Description (optional)",
            rows: 4,
            maxLength: 2000,
          },
          {
            kind: "url",
            name: "youtube_url",
            label: "YouTube link (optional)",
            placeholder: "https://www.youtube.com/watch?v=...",
            maxLength: 500,
            help: "A timestamp such as &t=95s makes the video start at that moment.",
          },
          {
            kind: "text",
            name: "video_title",
            label: "Video title (optional)",
            maxLength: 200,
          },
          {
            kind: "text",
            name: "channel_name",
            label: "Channel (optional)",
            maxLength: 200,
          },
        ]}
      />
    </div>
  );
}

export default function AddTechniquePage(
  props: PageProps<"/admin/techniques/new">,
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
          <p className={eyebrowClass}>Admin</p>
          <h1 className="text-4xl font-bold tracking-tight">Add a technique</h1>
          <p className="mt-3 text-zinc-400">
            Techniques added here are published immediately. Every technique
            needs a starting position.
          </p>
        </header>

        <Suspense fallback={<div className="mt-8 h-96" />}>
          <AddTechniqueContent searchParams={props.searchParams} />
        </Suspense>
      </div>
    </main>
  );
}
