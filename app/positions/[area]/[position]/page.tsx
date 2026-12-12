import Link from "next/link";
import { Suspense } from "react";
import { notFound } from "next/navigation";
import { getCurrentProfile, isStaff } from "@/lib/auth/profile";
import { createClient } from "@/lib/supabase/server";

type PositionDetails = {
  id: string;
  name: string;
  slug: string;
  description: string | null;
  applicability: string;
};

type ChildPosition = {
  name: string;
  slug: string;
  description: string | null;
  display_level: string;
  display_order: number;
};

type Technique = {
  name: string;
  slug: string;
  description: string | null;
  technique_type: string;
  difficulty: string;
  applicability: string;
  perspective: string;
  display_order: number;
};

async function getPosition(
  areaSlug: string,
  positionSlug: string,
): Promise<PositionDetails | null> {
  const supabase = await createClient();

  const { data, error } = await supabase
    .from("position_areas")
    .select(
      `
      positions!position_areas_position_id_fkey!inner (
        id,
        name,
        slug,
        description,
        applicability
      ),
      areas!inner (
        slug
      )
    `,
    )
    .eq("areas.slug", areaSlug)
    .eq("positions.slug", positionSlug)
    .maybeSingle();

  if (error) {
    throw new Error(`Failed to load position: ${error.message}`);
  }

  if (!data) {
    return null;
  }

  const position = Array.isArray(data.positions)
    ? data.positions[0]
    : data.positions;

  return position;
}

async function getChildPositions(
  areaSlug: string,
  parentPositionId: string,
): Promise<ChildPosition[]> {
  const supabase = await createClient();

  const { data, error } = await supabase
    .from("position_areas")
    .select(
      `
      display_level,
      display_order,
      positions!position_areas_position_id_fkey!inner (
        name,
        slug,
        description
      ),
      areas!inner (
        slug
      )
    `,
    )
    .eq("areas.slug", areaSlug)
    .eq("parent_position_id", parentPositionId)
    .order("display_order", { ascending: true });

  if (error) {
    throw new Error(`Failed to load position variants: ${error.message}`);
  }

  return data.map((item) => {
    const position = Array.isArray(item.positions)
      ? item.positions[0]
      : item.positions;

    return {
      name: position.name,
      slug: position.slug,
      description: position.description,
      display_level: item.display_level,
      display_order: item.display_order,
    };
  });
}

async function getTechniques(positionId: string): Promise<Technique[]> {
  const supabase = await createClient();

  const { data, error } = await supabase
    .from("technique_positions")
    .select(
      `
      perspective,
      display_order,
      techniques!inner (
        name,
        slug,
        description,
        technique_type,
        difficulty,
        applicability
      )
    `,
    )
    .eq("position_id", positionId)
    .eq("relation_type", "start")
    .order("display_order", { ascending: true });

  if (error) {
    throw new Error(`Failed to load techniques: ${error.message}`);
  }

  return data.map((item) => {
    const technique = Array.isArray(item.techniques)
      ? item.techniques[0]
      : item.techniques;

    return {
      name: technique.name,
      slug: technique.slug,
      description: technique.description,
      technique_type: technique.technique_type,
      difficulty: technique.difficulty,
      applicability: technique.applicability,
      perspective: item.perspective,
      display_order: item.display_order,
    };
  });
}

async function getAliases(positionId: string): Promise<string[]> {
  const supabase = await createClient();

  const { data, error } = await supabase
    .from("position_aliases")
    .select("alias")
    .eq("position_id", positionId)
    .order("alias");

  if (error) {
    throw new Error(`Failed to load aliases: ${error.message}`);
  }

  return data.map((item) => item.alias);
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

async function PositionContent({
  params,
}: {
  params: Promise<{ area: string; position: string }>;
}) {
  const { area: areaSlug, position: positionSlug } = await params;
  const position = await getPosition(areaSlug, positionSlug);

  if (!position) {
    notFound();
  }

  const [children, aliases, techniques, profile] = await Promise.all([
    getChildPositions(areaSlug, position.id),
    getAliases(position.id),
    getTechniques(position.id),
    getCurrentProfile(),
  ]);

  // Admins add techniques directly; everyone else suggests them. Either way
  // the form opens with this position already selected. Logged-out visitors
  // are sent to log in first and then come back to the same form.
  const staff = isStaff(profile);
  const encodedSlug = encodeURIComponent(position.slug);
  const suggestHref = staff
    ? `/admin/techniques/new?position=${encodedSlug}`
    : `/submit/technique?position=${encodedSlug}`;

  return (
    <main className="flex-1 bg-zinc-950 text-white">
      <div className="mx-auto w-full max-w-5xl px-5 py-10 sm:px-8 sm:py-16">
        <Link
          href={`/positions/${areaSlug}`}
          className="text-sm font-medium text-zinc-400 transition hover:text-emerald-400"
        >
          ← Back to {areaSlug.replaceAll("-", " ")}
        </Link>

        <header className="mb-10 mt-8">
          <p className="mb-2 text-sm font-semibold uppercase tracking-[0.25em] text-emerald-400">
            Position
          </p>

          <h1 className="text-4xl font-bold tracking-tight sm:text-5xl">
            {position.name}
          </h1>

          {position.description && (
            <p className="mt-4 max-w-2xl text-base leading-7 text-zinc-400 sm:text-lg">
              {position.description}
            </p>
          )}

          <div className="mt-5 flex flex-wrap gap-2">
            <span className="rounded-full bg-emerald-400/10 px-3 py-1.5 text-xs font-medium text-emerald-400">
              {formatApplicability(position.applicability)}
            </span>

            {aliases.map((alias) => (
              <span
                key={alias}
                className="rounded-full border border-zinc-700 px-3 py-1.5 text-xs text-zinc-400"
              >
                {alias}
              </span>
            ))}
          </div>
        </header>

        {children.length > 0 && (
          <section>
            <h2 className="mb-5 text-xl font-semibold">Variants</h2>

            <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
              {children.map((child) => (
                <Link
                  key={child.slug}
                  href={`/positions/${areaSlug}/${child.slug}`}
                  className="group rounded-2xl border border-zinc-800 bg-zinc-900 p-5 transition hover:border-emerald-500 hover:bg-zinc-900/80"
                >
                  <div className="flex items-start justify-between gap-4">
                    <h3 className="text-lg font-semibold">{child.name}</h3>

                    <div className="flex items-center gap-3">
                      <span className="rounded-full bg-emerald-400/10 px-2.5 py-1 text-xs font-medium text-emerald-400">
                        {child.display_level}
                      </span>

                      <span
                        aria-hidden="true"
                        className="text-zinc-500 transition group-hover:translate-x-1 group-hover:text-emerald-400"
                      >
                        →
                      </span>
                    </div>
                  </div>

                  {child.description && (
                    <p className="mt-2 text-sm leading-6 text-zinc-400">
                      {child.description}
                    </p>
                  )}
                </Link>
              ))}
            </div>
          </section>
        )}

        <section className={children.length > 0 ? "mt-12" : ""}>
          <div className="mb-5 flex flex-wrap items-baseline justify-between gap-x-4 gap-y-1">
            <h2 className="text-xl font-semibold">Techniques</h2>

            {techniques.length > 0 && (
              <Link
                href={suggestHref}
                className="text-sm font-medium text-zinc-400 transition hover:text-emerald-400"
              >
                {staff ? "Add a technique" : "Suggest a technique"}
              </Link>
            )}
          </div>

          {techniques.length > 0 ? (
            <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
              {techniques.map((technique) => (
                <Link
                  key={technique.slug}
                  href={`/techniques/${technique.slug}`}
                  className="group rounded-2xl border border-zinc-800 bg-zinc-900 p-5 transition hover:border-emerald-500 hover:bg-zinc-900/80"
                >
                  <div className="flex items-start justify-between gap-4">
                    <h3 className="text-lg font-semibold">{technique.name}</h3>

                    <span
                      aria-hidden="true"
                      className="text-zinc-500 transition group-hover:translate-x-1 group-hover:text-emerald-400"
                    >
                      →
                    </span>
                  </div>

                  {technique.description && (
                    <p className="mt-2 text-sm leading-6 text-zinc-400">
                      {technique.description}
                    </p>
                  )}

                  <div className="mt-4 flex flex-wrap gap-2">
                    <span className="rounded-full bg-emerald-400/10 px-2.5 py-1 text-xs font-medium capitalize text-emerald-400">
                      {technique.technique_type}
                    </span>

                    <span className="rounded-full border border-zinc-700 px-2.5 py-1 text-xs capitalize text-zinc-400">
                      {technique.difficulty}
                    </span>

                    <span className="rounded-full border border-zinc-700 px-2.5 py-1 text-xs text-zinc-400">
                      {formatApplicability(technique.applicability)}
                    </span>

                    {technique.perspective !== "neutral" && (
                      <span className="rounded-full border border-zinc-700 px-2.5 py-1 text-xs capitalize text-zinc-400">
                        {technique.perspective}
                      </span>
                    )}
                  </div>
                </Link>
              ))}
            </div>
          ) : (
            <div className="rounded-2xl border border-zinc-800 bg-zinc-900 p-6">
              <p className="text-zinc-400">
                No techniques have been added for this position yet.
              </p>

              <Link
                href={suggestHref}
                className="mt-4 inline-flex h-11 items-center rounded-xl bg-emerald-500 px-5 text-sm font-semibold text-zinc-950 transition hover:bg-emerald-400"
              >
                {staff ? "Add the first technique" : "Suggest the first technique"}
              </Link>
            </div>
          )}
        </section>
      </div>
    </main>
  );
}

export default function PositionPage({
  params,
}: {
  params: Promise<{ area: string; position: string }>;
}) {
  return (
    <Suspense
      fallback={
        <main className="flex-1 bg-zinc-950 text-white">
          <div className="mx-auto w-full max-w-5xl px-5 py-10 sm:px-8 sm:py-16">
            <p className="text-zinc-400">Loading position...</p>
          </div>
        </main>
      }
    >
      <PositionContent params={params} />
    </Suspense>
  );
}
