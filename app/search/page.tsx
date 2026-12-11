"use client";

import Link from "next/link";
import { FormEvent, useState } from "react";
import { createClient } from "@/lib/supabase/client";

type PositionResult = {
  id: string;
  name: string;
  slug: string;
  description: string | null;
  areaSlug?: string | null;
  matchedAlias?: string;
};

type TechniqueResult = {
  id: string;
  name: string;
  slug: string;
  description: string | null;
  technique_type: string;
  difficulty: string;
  applicability: string;
};


function getPrimaryAreaSlug(
  positionAreas:
    | {
        is_primary: boolean;
        areas:
          | { slug: string }
          | { slug: string }[];
      }[]
    | null
    | undefined
): string | null {
  if (!positionAreas || positionAreas.length === 0) {
    return null;
  }

  const primaryArea = positionAreas.find(
    (item) => item.is_primary
  );

  if (!primaryArea) {
    return null;
  }

  const area = Array.isArray(primaryArea.areas)
    ? primaryArea.areas[0]
    : primaryArea.areas;

  return area?.slug ?? null;
}


export default function SearchPage() {

  const [query, setQuery] = useState("");
  const [positions, setPositions] = useState<PositionResult[]>([]);
  const [techniques, setTechniques] = useState<TechniqueResult[]>([]);
  const [loading, setLoading] = useState(false);
  const [searched, setSearched] = useState(false);
  const [error, setError] = useState<string | null>(null);


  async function handleSearch(event: FormEvent<HTMLFormElement>) {

    event.preventDefault();

    const searchTerm = query.trim();

    if (searchTerm.length < 2) {

      setError("Enter at least 2 characters.");

      return;

    }


    setLoading(true);
    setError(null);
    setSearched(true);

    try {

      const supabase = await createClient();

      const [positionResponse, aliasResponse, techniqueResponse] =

        await Promise.all([
          supabase
            .from("positions")
            .select(`
              id,
              name,
              slug,
              description,
              position_areas!position_areas_position_id_fkey!inner (
                is_primary,
                areas!position_areas_area_id_fkey!inner (
                  slug
                )
              )
            `)
            .eq("is_active", true)
            .eq("position_areas.is_primary", true)
            .ilike("name", "%" + searchTerm + "%")
            .limit(20),

          supabase
            .from("position_aliases")
            .select(`
              alias,
              positions!position_aliases_position_id_fkey!inner (
                id,
                name,
                slug,
                description,
                is_active,
                position_areas!position_areas_position_id_fkey!inner (
                  is_primary,
                  areas!position_areas_area_id_fkey!inner (
                    slug
                  )
                )
              )
            `)
            .ilike("alias", "%" + searchTerm + "%")
            .eq("positions.is_active", true)
            .eq("positions.position_areas.is_primary", true)
            .limit(20),

          supabase
            .from("techniques")
            .select(`
              id,
              name,
              slug,
              description,
              technique_type,
              difficulty,
              applicability
            `)
            .eq("status", "published")
            .ilike("name", "%" + searchTerm + "%")
            .limit(20),
        ]);



      if (positionResponse.error) {

        throw new Error(positionResponse.error.message);

      }



      if (aliasResponse.error) {

        throw new Error(aliasResponse.error.message);

      }



      if (techniqueResponse.error) {

        throw new Error(techniqueResponse.error.message);

      }



      const positionMap = new Map<string, PositionResult>();



      for (const position of positionResponse.data ?? []) {
        positionMap.set(position.id, {
          id: position.id,
          name: position.name,
          slug: position.slug,
          description: position.description,
          areaSlug: getPrimaryAreaSlug(position.position_areas),
        });
      }



      for (const aliasItem of aliasResponse.data ?? []) {
        const position = Array.isArray(aliasItem.positions)
          ? aliasItem.positions[0]
          : aliasItem.positions;

        if (!position) {
          continue;
        }

        const existing = positionMap.get(position.id);

        positionMap.set(position.id, {
          id: position.id,
          name: position.name,
          slug: position.slug,
          description: position.description,
          areaSlug:
            existing?.areaSlug ??
            getPrimaryAreaSlug(position.position_areas),
          matchedAlias:
            existing?.matchedAlias ??
            aliasItem.alias,
        });
      }

      setPositions(Array.from(positionMap.values()));

      setTechniques(techniqueResponse.data ?? []);

    } catch (searchError) {

      setPositions([]);

      setTechniques([]);



      setError(

        searchError instanceof Error

          ? searchError.message

          : "Search failed."

      );

    } finally {

      setLoading(false);

    }

  }



  return (

    <main className="flex-1 bg-zinc-950 text-white">

      <div className="mx-auto w-full max-w-5xl px-5 py-10 sm:px-8 sm:py-16">

        <Link

          href="/"

          className="text-sm font-medium text-zinc-400 transition hover:text-emerald-400"

        >

          ← Explore

        </Link>



        <header className="mb-8 mt-8">

          <p className="mb-2 text-sm font-semibold uppercase tracking-[0.25em] text-emerald-400">

            Shaka BJJ

          </p>



          <h1 className="text-4xl font-bold tracking-tight sm:text-5xl">

            Search

          </h1>



          <p className="mt-4 max-w-2xl text-base leading-7 text-zinc-400 sm:text-lg">

            Search positions, aliases and techniques.

          </p>

        </header>



        <form

          onSubmit={handleSearch}

          className="flex flex-col gap-3 sm:flex-row"

        >

          <label htmlFor="search" className="sr-only">

            Search positions and techniques

          </label>



          <input

            id="search"

            type="search"

            value={query}

            onChange={(event) => setQuery(event.target.value)}

            placeholder="Try: Z Guard, SLX, armbar..."

            autoComplete="off"

            className="h-12 w-full rounded-xl border border-zinc-700 bg-zinc-900 px-4 text-white outline-none transition placeholder:text-zinc-500 focus:border-emerald-500"

          />



          <button

            type="submit"

            disabled={loading}

            className="h-12 rounded-xl bg-emerald-500 px-6 font-semibold text-zinc-950 transition hover:bg-emerald-400 disabled:cursor-not-allowed disabled:opacity-50"

          >

            {loading ? "Searching..." : "Search"}

          </button>

        </form>



        {error && (

          <p className="mt-4 text-sm text-red-400">

            {error}

          </p>

        )}



        {!loading && searched && !error && (

          <div className="mt-12 space-y-12">

            <section>

              <h2 className="mb-5 text-xl font-semibold">

                Positions

              </h2>



              {positions.length > 0 ? (

                <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
                  {positions.map((position) => (
                    <Link
                      key={position.id}
                      href={
                        position.areaSlug
                          ? "/positions/" +
                            position.areaSlug +
                            "/" +
                            position.slug
                          : "#"
                      }
                      className="group block rounded-2xl border border-zinc-800 bg-zinc-900 p-5 transition hover:border-emerald-500 hover:bg-zinc-900/80"
                    >
                      <h3 className="text-lg font-semibold">
                        {position.name}
                      </h3>

                      {position.matchedAlias && (
                        <p className="mt-1 text-sm font-medium text-emerald-400">
                          Also known as: {position.matchedAlias}
                        </p>
                      )}

                      {position.description && (
                        <p className="mt-2 text-sm leading-6 text-zinc-400">
                          {position.description}
                        </p>
                      )}

                    </Link>
                  ))}
                </div>

              ) : (

                <p className="text-zinc-500">

                  No matching positions.

                </p>

              )}

            </section>



            <section>

              <h2 className="mb-5 text-xl font-semibold">

                Techniques

              </h2>



              {techniques.length > 0 ? (

                <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">

                  {techniques.map((technique) => (

                    <Link

                      key={technique.id}

                      href={"/techniques/" + technique.slug}

                      className="group rounded-2xl border border-zinc-800 bg-zinc-900 p-5 transition hover:border-emerald-500 hover:bg-zinc-900/80"

                    >

                      <div className="flex items-start justify-between gap-4">

                        <h3 className="text-lg font-semibold">

                          {technique.name}

                        </h3>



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

                        <span className="rounded-full bg-emerald-400/10 px-2.5 py-1 text-xs capitalize text-emerald-400">

                          {technique.technique_type}

                        </span>



                        <span className="rounded-full border border-zinc-700 px-2.5 py-1 text-xs capitalize text-zinc-400">

                          {technique.difficulty}

                        </span>

                      </div>

                    </Link>

                  ))}

                </div>

              ) : (

                <p className="text-zinc-500">

                  No matching techniques.

                </p>

              )}

            </section>

          </div>

        )}

      </div>

    </main>

  );

}