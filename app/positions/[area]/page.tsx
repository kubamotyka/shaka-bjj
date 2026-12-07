import Link from "next/link";
import { notFound } from "next/navigation";
import { createClient } from "@/lib/supabase/server";
import {Suspense} from "react";



type Position = {
  name: string;
  slug: string;
  description: string | null;
  display_level: string;
  display_order: number;
  parent_position_id: string | null;
};



type Area = {
  name: string;
  slug: string;
  description: string | null;
};



async function getArea(slug: string): Promise<Area | null> {

  const supabase = await createClient();

  const { data, error } = await supabase

    .from("areas")

    .select("name, slug, description")

    .eq("slug", slug)

    .eq("is_active", true)

    .maybeSingle();



  if (error) {

    throw new Error(`Failed to load area: ${error.message}`);

  }



  return data;

}



async function getPositions(areaSlug: string): Promise<Position[]> {

  const supabase = await createClient();

  const { data, error } = await supabase

    .from("position_areas")

    .select(`
      parent_position_id,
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
    `)

    .eq("areas.slug", areaSlug)

    .order("display_order", { ascending: true });



  if (error) {

    throw new Error(`Failed to load positions: ${error.message}`);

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
      parent_position_id: item.parent_position_id,
    };
  });
}


async function AreaContent({params,}: {params: Promise<{ area: string }>;}) {

  const { area: areaSlug } = await params;

  const area = await getArea(areaSlug);


  if (!area) {
    notFound();
  }

  const positions = await getPositions(areaSlug);

  const rootPositions = positions.filter((position) => position.parent_position_id === null);

  return (

    <main className="min-h-screen bg-zinc-950 text-white">
      <div className="mx-auto w-full max-w-5xl px-5 py-10 sm:px-8 sm:py-16">
        <Link
          href="/"
          className="text-sm font-medium text-zinc-400 transition hover:text-emerald-400"
        >
          ← Explore
        </Link>



        <header className="mb-10 mt-8">

          <p className="mb-2 text-sm font-semibold uppercase tracking-[0.25em] text-emerald-400">
            Positions
          </p>



          <h1 className="text-4xl font-bold tracking-tight sm:text-5xl">
            {area.name}
          </h1>



          {area.description && (
            <p className="mt-4 max-w-2xl text-base leading-7 text-zinc-400 sm:text-lg">
              {area.description}
            </p>
          )}
        </header>



        {rootPositions.length > 0 ? (

          <section className="grid grid-cols-1 gap-3 sm:grid-cols-2">

            {rootPositions.map((position) => (

              <Link
                key={position.slug}
                href={`/positions/${area.slug}/${position.slug}`}
                className="group rounded-2xl border border-zinc-800 bg-zinc-900 p-5 transition hover:border-emerald-500 hover:bg-zinc-900/80"
              >

                <div className="flex items-start justify-between gap-4">
                  <h2 className="text-lg font-semibold">
                    {position.name}
                  </h2>

                  <div className="flex items-center gap-3">
                    <span className="rounded-full bg-emerald-400/10 px-2.5 py-1 text-xs font-medium text-emerald-400">
                      {position.display_level}
                    </span>

                    <span
                      aria-hidden="true"
                      className="text-zinc-500 transition group-hover:translate-x-1 group-hover:text-emerald-400"
                    >
                      →
                    </span>
                  </div>
                </div>



                {position.description && (
                  <p className="mt-2 text-sm leading-6 text-zinc-400">
                    {position.description}
                  </p>
                )}
              </Link>

            ))}

          </section>

        ) : (

          <div className="group rounded-2xl border border-zinc-800 bg-zinc-900 p-6">
            <p className="text-zinc-400">
              Positions for this area will be added soon.
            </p>
          </div>
        )}
      </div>
    </main>
  );
}

export default function AreaPage({params,}: {params: Promise<{ area: string }>;}) {

  return (

    <Suspense

      fallback={

        <main className="min-h-screen bg-zinc-950 text-white">

          <div className="mx-auto w-full max-w-5xl px-5 py-10 sm:px-8 sm:py-16">

            <p className="text-zinc-400">Loading positions...</p>

          </div>

        </main>

      }

    >

      <AreaContent params={params} />

    </Suspense>

  );
}