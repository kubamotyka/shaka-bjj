import type { Metadata } from "next";
import Link from "next/link";
import { Suspense } from "react";
import { cardClass, eyebrowClass, linkClass } from "@/app/auth/styles";
import { withdrawSubmission } from "@/app/submissions/actions";
import { requireUser } from "@/lib/auth/profile";
import { createClient } from "@/lib/supabase/server";

export const metadata: Metadata = {
  title: "My submissions",
};

type TechniqueRef = { name: string; slug: string };
type VideoRef = { title: string | null; youtube_video_id: string };
type PositionRef = { name: string };

type SubmissionRow = {
  id: string;
  type: string;
  status: string;
  title: string | null;
  message: string | null;
  youtube_url: string | null;
  review_note: string | null;
  created_at: string;
  technique: TechniqueRef | TechniqueRef[] | null;
  video: VideoRef | VideoRef[] | null;
  position: PositionRef | PositionRef[] | null;
};

const TYPE_LABELS: Record<string, string> = {
  new_technique: "New technique",
  new_video: "New video",
  broken_link: "Broken link",
  incorrect_info: "Incorrect information",
};

const STATUS_STYLES: Record<string, string> = {
  pending: "bg-zinc-800 text-zinc-300",
  approved: "bg-emerald-400/10 text-emerald-400",
  rejected: "bg-red-500/10 text-red-300",
};

function oneOrNull<T>(value: T | T[] | null): T | null {
  if (Array.isArray(value)) {
    return value[0] ?? null;
  }

  return value;
}

const dateFormat = new Intl.DateTimeFormat("en-GB", {
  dateStyle: "medium",
  timeZone: "UTC",
});

async function getSubmissions(userId: string): Promise<SubmissionRow[]> {
  const supabase = await createClient();

  const { data, error } = await supabase
    .from("submissions")
    .select(
      `
      id,
      type,
      status,
      title,
      message,
      youtube_url,
      review_note,
      created_at,
      technique:techniques ( name, slug ),
      video:videos ( title, youtube_video_id ),
      position:positions ( name )
    `,
    )
    .eq("submitted_by", userId)
    .order("created_at", { ascending: false });

  if (error) {
    throw new Error(`Failed to load submissions: ${error.message}`);
  }

  return data as unknown as SubmissionRow[];
}

function Subject({ row }: { row: SubmissionRow }) {
  const technique = oneOrNull(row.technique);
  const video = oneOrNull(row.video);
  const position = oneOrNull(row.position);

  if (row.type === "new_technique") {
    return (
      <>
        <h2 className="text-lg font-semibold">{row.title}</h2>
        {position && (
          <p className="mt-1 text-sm text-zinc-500">Starts from {position.name}</p>
        )}
      </>
    );
  }

  const heading = technique?.name ?? video?.title ?? "Item no longer available";

  return (
    <>
      <h2 className="text-lg font-semibold">
        {technique ? (
          <Link
            href={`/techniques/${technique.slug}`}
            className="transition hover:text-emerald-400"
          >
            {heading}
          </Link>
        ) : (
          heading
        )}
      </h2>
      {row.type !== "new_video" && video && (
        <p className="mt-1 text-sm text-zinc-500">
          Video: {video.title ?? video.youtube_video_id}
        </p>
      )}
    </>
  );
}

async function SubmissionsContent() {
  const profile = await requireUser("/account/submissions");
  const submissions = await getSubmissions(profile.id);

  if (submissions.length === 0) {
    return (
      <div className={`${cardClass} mt-8`}>
        <p className="text-zinc-400">
          You have not sent any suggestions yet.{" "}
          <Link href="/submit/technique" className={linkClass}>
            Suggest a technique
          </Link>
          , or open a technique page to suggest a video or report a problem.
        </p>
      </div>
    );
  }

  return (
    <ul className="mt-8 space-y-4">
      {submissions.map((row) => (
        <li key={row.id} className={cardClass}>
          <div className="flex flex-wrap items-center gap-2">
            <span className="rounded-full border border-zinc-700 px-2.5 py-1 text-xs text-zinc-400">
              {TYPE_LABELS[row.type] ?? row.type}
            </span>
            <span
              className={`rounded-full px-2.5 py-1 text-xs font-medium capitalize ${
                STATUS_STYLES[row.status] ?? STATUS_STYLES.pending
              }`}
            >
              {row.status}
            </span>
            <span className="text-xs text-zinc-500">
              {dateFormat.format(new Date(row.created_at))}
            </span>
          </div>

          <div className="mt-3">
            <Subject row={row} />
          </div>

          {row.youtube_url && (
            <p className="mt-2 break-all text-sm">
              <a
                href={row.youtube_url}
                target="_blank"
                rel="noopener noreferrer"
                className={linkClass}
              >
                {row.youtube_url}
              </a>
            </p>
          )}

          {row.message && (
            <p className="mt-3 whitespace-pre-line text-sm leading-6 text-zinc-400">
              {row.message}
            </p>
          )}

          {row.review_note && (
            <p className="mt-3 rounded-xl border border-zinc-800 bg-zinc-950 px-4 py-3 text-sm text-zinc-300">
              <span className="font-medium text-zinc-200">Reviewer: </span>
              {row.review_note}
            </p>
          )}

          {row.status === "pending" && (
            <form action={withdrawSubmission} className="mt-4">
              <input type="hidden" name="id" value={row.id} />
              <button
                type="submit"
                className="text-sm font-medium text-zinc-400 transition hover:text-red-300"
              >
                Withdraw
              </button>
            </form>
          )}
        </li>
      ))}
    </ul>
  );
}

export default function SubmissionsPage() {
  return (
    <main className="flex-1 bg-zinc-950 text-white">
      <div className="mx-auto w-full max-w-2xl px-5 py-10 sm:px-8 sm:py-16">
        <header>
          <p className={eyebrowClass}>Contribute</p>
          <h1 className="text-4xl font-bold tracking-tight">My submissions</h1>
          <p className="mt-3 text-zinc-400">
            Everything you have sent, and what happened to it.
          </p>
        </header>

        <Suspense fallback={<div className="mt-8 h-64" />}>
          <SubmissionsContent />
        </Suspense>
      </div>
    </main>
  );
}
