import Link from "next/link";
import { Suspense } from "react";
import { notFound } from "next/navigation";
import Disclosure from "@/components/submissions/disclosure";
import {
  ReportTechniqueForm,
  ReportVideoForm,
  SuggestVideoForm,
} from "@/components/submissions/forms";
import LoginPrompt from "@/components/submissions/login-prompt";
import { getCurrentProfile } from "@/lib/auth/profile";
import { createClient } from "@/lib/supabase/server";

type TechniqueDetails = {
  id: string;
  name: string;
  slug: string;
  description: string | null;
  technique_type: string;
  difficulty: string;
  applicability: string;
};

type TechniquePosition = {
  id: string;
  name: string;
  slug: string;
  perspective: string;
  relation_type: string;
  is_primary: boolean;
};

type TechniqueVideo = {
  id: string;
  video_id: string;
  youtube_video_id: string;
  title: string | null;
  channel_name: string | null;
  language_code: string;
  start_seconds: number | null;
  end_seconds: number | null;
  notes: string | null;
  is_primary: boolean;
  display_order: number;
};

async function getTechnique(
  techniqueSlug: string,
): Promise<TechniqueDetails | null> {
  const supabase = await createClient();

  const { data, error } = await supabase
    .from("techniques")
    .select(
      `
      id,
      name,
      slug,
      description,
      technique_type,
      difficulty,
      applicability
    `,
    )
    .eq("slug", techniqueSlug)
    .eq("status", "published")
    .maybeSingle();

  if (error) {
    throw new Error(`Failed to load technique: ${error.message}`);
  }

  return data;
}

async function getTechniquePositions(
  techniqueId: string,
): Promise<TechniquePosition[]> {
  const supabase = await createClient();

  const { data, error } = await supabase
    .from("technique_positions")
    .select(
      `
      perspective,
      relation_type,
      is_primary,
      positions!inner (
        id,
        name,
        slug
      )
    `,
    )
    .eq("technique_id", techniqueId)
    .order("is_primary", { ascending: false });

  if (error) {
    throw new Error(`Failed to load technique positions: ${error.message}`);
  }

  return data.map((item) => {
    const position = Array.isArray(item.positions)
      ? item.positions[0]
      : item.positions;

    return {
      id: position.id,
      name: position.name,
      slug: position.slug,
      perspective: item.perspective,
      relation_type: item.relation_type,
      is_primary: item.is_primary,
    };
  });
}

async function getPrimaryAreaSlug(positionId: string): Promise<string | null> {
  const supabase = await createClient();

  const { data, error } = await supabase
    .from("position_areas")
    .select("areas!inner ( slug )")
    .eq("position_id", positionId)
    .eq("is_primary", true)
    .maybeSingle();

  if (error) {
    throw new Error(`Failed to load position area: ${error.message}`);
  }

  const area = Array.isArray(data?.areas) ? data.areas[0] : data?.areas;

  return area?.slug ?? null;
}

async function getTechniqueVideos(
  techniqueId: string,
): Promise<TechniqueVideo[]> {
  const supabase = await createClient();

  const { data, error } = await supabase
    .from("technique_videos")
    .select(
      `
      id,
      start_seconds,
      end_seconds,
      notes,
      is_primary,
      display_order,
      videos!inner (
        id,
        youtube_video_id,
        title,
        channel_name,
        language_code
      )
    `,
    )
    .eq("technique_id", techniqueId)
    .order("is_primary", { ascending: false })
    .order("display_order", { ascending: true });

  if (error) {
    throw new Error(`Failed to load technique videos: ${error.message}`);
  }

  return data.map((item) => {
    const video = Array.isArray(item.videos) ? item.videos[0] : item.videos;

    return {
      id: item.id,
      video_id: video.id,
      youtube_video_id: video.youtube_video_id,
      title: video.title,
      channel_name: video.channel_name,
      language_code: video.language_code,
      start_seconds: item.start_seconds,
      end_seconds: item.end_seconds,
      notes: item.notes,
      is_primary: item.is_primary,
      display_order: item.display_order,
    };
  });
}

function formatApplicability(value: string) {
  switch (value) {
    case "gi_only":
      return "Gi";
    case "no_gi_only":
      return "No-Gi";
    case "gi_focused":
      return "Gi focused";
    case "no_gi_focused":
      return "No-Gi focused";
    default:
      return "Gi & No-Gi";
  }
}

function formatTechniqueType(value: string) {
  return value
    .split("_")
    .map((word) => word.charAt(0).toUpperCase() + word.slice(1))
    .join(" ");
}

function formatDifficulty(value: string) {
  return value.charAt(0).toUpperCase() + value.slice(1);
}

function formatPerspective(value: string) {
  return value.charAt(0).toUpperCase() + value.slice(1);
}

function formatTime(seconds: number) {
  const minutes = Math.floor(seconds / 60);
  const remainingSeconds = seconds % 60;

  return `${minutes}:${remainingSeconds.toString().padStart(2, "0")}`;
}

function buildYouTubeUrl(videoId: string, startSeconds: number | null): string {
  const baseUrl = "https://www.youtube.com/watch?v=" + videoId;

  if (startSeconds === null) {
    return baseUrl;
  }

  return baseUrl + "&t=" + startSeconds + "s";
}

async function TechniqueContent({
  params,
}: {
  params: Promise<{ technique: string }>;
}) {
  const { technique: techniqueSlug } = await params;
  const technique = await getTechnique(techniqueSlug);

  if (!technique) {
    notFound();
  }

  const [positions, videos, profile] = await Promise.all([
    getTechniquePositions(technique.id),
    getTechniqueVideos(technique.id),
    getCurrentProfile(),
  ]);

  const primaryPosition =
    positions.find(
      (position) => position.is_primary && position.relation_type === "start",
    ) ?? positions.find((position) => position.relation_type === "start");

  const primaryAreaSlug = primaryPosition
    ? await getPrimaryAreaSlug(primaryPosition.id)
    : null;

  const canSubmit = profile !== null && !profile.is_banned;
  const returnPath = `/techniques/${technique.slug}`;

  return (
    <main className="flex-1 bg-zinc-950 text-white">
      <div className="mx-auto w-full max-w-5xl px-5 py-10 sm:px-8 sm:py-16">
        {primaryPosition && primaryAreaSlug ? (
          <Link
            href={`/positions/${primaryAreaSlug}/${primaryPosition.slug}`}
            className="text-sm font-medium text-zinc-400 transition hover:text-emerald-400"
          >
            ← Back to {primaryPosition.name}
          </Link>
        ) : (
          <Link
            href="/"
            className="text-sm font-medium text-zinc-400 transition hover:text-emerald-400"
          >
            ← Explore
          </Link>
        )}

        <header className="mb-12 mt-8">
          <p className="mb-2 text-sm font-semibold uppercase tracking-[0.25em] text-emerald-400">
            Technique
          </p>

          <h1 className="text-4xl font-bold tracking-tight sm:text-5xl">
            {technique.name}
          </h1>

          {technique.description && (
            <p className="mt-4 max-w-2xl text-base leading-7 text-zinc-400 sm:text-lg">
              {technique.description}
            </p>
          )}

          <div className="mt-5 flex flex-wrap gap-2">
            <span className="rounded-full bg-emerald-400/10 px-3 py-1.5 text-xs font-medium text-emerald-400">
              {formatTechniqueType(technique.technique_type)}
            </span>

            <span className="rounded-full border border-zinc-700 px-3 py-1.5 text-xs text-zinc-400">
              {formatDifficulty(technique.difficulty)}
            </span>

            <span className="rounded-full border border-zinc-700 px-3 py-1.5 text-xs text-zinc-400">
              {formatApplicability(technique.applicability)}
            </span>
          </div>
        </header>

        {positions.length > 0 && (
          <section className="mb-12">
            <h2 className="mb-5 text-xl font-semibold">Positions</h2>

            <div className="flex flex-wrap gap-2">
              {positions.map((position) => (
                <span
                  key={position.slug + "-" + position.relation_type}
                  className="rounded-full border border-zinc-700 bg-zinc-900 px-3 py-2 text-sm text-zinc-300"
                >
                  {position.name}
                  {" · "}
                  {formatPerspective(position.perspective)}
                </span>
              ))}
            </div>
          </section>
        )}

        <section>
          <h2 className="mb-5 text-xl font-semibold">Instructional videos</h2>

          {videos.length > 0 ? (
            <div className="grid grid-cols-1 gap-4">
              {videos.map((video) => {
                const youtubeUrl = buildYouTubeUrl(
                  video.youtube_video_id,
                  video.start_seconds,
                );

                return (
                  <div key={video.id}>
                    <a
                      href={youtubeUrl}
                      target="_blank"
                      rel="noopener noreferrer"
                      className="group block rounded-2xl border border-zinc-800 bg-zinc-900 p-5 transition hover:border-emerald-500 hover:bg-zinc-900/80"
                    >
                      <div className="flex items-start justify-between gap-4">
                        <div>
                          <h3 className="text-lg font-semibold">
                            {video.title ?? "Watch on YouTube"}
                          </h3>

                          {video.channel_name && (
                            <p className="mt-1 text-sm text-zinc-500">
                              {video.channel_name}
                            </p>
                          )}
                        </div>

                        <span
                          aria-hidden="true"
                          className="text-xl text-zinc-500 transition group-hover:translate-x-1 group-hover:text-emerald-400"
                        >
                          →
                        </span>
                      </div>

                      {video.start_seconds !== null && (
                        <p className="mt-4 text-sm font-medium text-emerald-400">
                          Starts at {formatTime(video.start_seconds)}
                          {video.end_seconds !== null && (
                            <>{" · ends at " + formatTime(video.end_seconds)}</>
                          )}
                        </p>
                      )}

                      {video.start_seconds === null && (
                        <p className="mt-4 text-sm text-zinc-400">
                          Full video
                        </p>
                      )}

                      {video.notes && (
                        <p className="mt-3 text-sm leading-6 text-zinc-400">
                          {video.notes}
                        </p>
                      )}
                    </a>

                    {canSubmit && (
                      <Disclosure
                        summary="Report a problem with this video"
                        className="mt-2"
                      >
                        <ReportVideoForm videoId={video.video_id} />
                      </Disclosure>
                    )}
                  </div>
                );
              })}
            </div>
          ) : (
            <div className="rounded-2xl border border-zinc-800 bg-zinc-900 p-6">
              <p className="text-zinc-400">
                Instructional videos for this technique will be added soon.
              </p>
            </div>
          )}
        </section>

        <section className="mt-12">
          <h2 className="mb-5 text-xl font-semibold">Help improve this page</h2>

          {profile === null ? (
            <LoginPrompt next={returnPath}>
              Know a better video, or spotted a mistake?
            </LoginPrompt>
          ) : profile.is_banned ? (
            <p className="text-sm text-zinc-400">
              Your account is restricted, so you cannot send submissions.
            </p>
          ) : (
            <div className="space-y-3">
              <Disclosure summary="Suggest another video">
                <SuggestVideoForm techniqueId={technique.id} />
              </Disclosure>

              <Disclosure summary="Report a mistake in this technique">
                <ReportTechniqueForm techniqueId={technique.id} />
              </Disclosure>
            </div>
          )}
        </section>
      </div>
    </main>
  );
}

export default function TechniquePage({
  params,
}: {
  params: Promise<{ technique: string }>;
}) {
  return (
    <Suspense
      fallback={
        <main className="flex-1 bg-zinc-950 text-white">
          <div className="mx-auto w-full max-w-5xl px-5 py-10 sm:px-8 sm:py-16">
            <p className="text-zinc-400">Loading technique...</p>
          </div>
        </main>
      }
    >
      <TechniqueContent params={params} />
    </Suspense>
  );
}
