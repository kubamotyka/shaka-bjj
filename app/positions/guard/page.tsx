import Link from "next/link";

import { Suspense } from "react";



import { supabase } from "@/lib/supabase/client";



type GuardPosition = {

  name: string;

  slug: string;

  description: string | null;

  display_level: string;

  display_order: number;

};



async function getGuardPositions(): Promise<GuardPosition[]> {

  const { data, error } = await supabase

    .from("position_areas")

    .select(`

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

    .eq("areas.slug", "guard")

    .order("display_order", { ascending: true });



  if (error) {

    throw new Error(`Failed to load Guard positions: ${error.message}`);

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



async function GuardPositionsList() {

  const guardPositions = await getGuardPositions();



  return (

    <section className="grid grid-cols-1 gap-3 sm:grid-cols-2">

      {guardPositions.map((position) => (

        <div

          key={position.slug}

          className="rounded-2xl border border-zinc-800 bg-zinc-900 p-5"

        >

          <div className="flex items-start justify-between gap-4">

            <h2 className="text-lg font-semibold">{position.name}</h2>



            <span className="rounded-full bg-emerald-400/10 px-2.5 py-1 text-xs font-medium text-emerald-400">

              {position.display_level}

            </span>

          </div>



          {position.description && (

            <p className="mt-2 text-sm leading-6 text-zinc-400">

              {position.description}

            </p>

          )}

        </div>

      ))}

    </section>

  );

}



function GuardPositionsLoading() {

  return (

    <section className="grid grid-cols-1 gap-3 sm:grid-cols-2">

      {Array.from({ length: 6 }).map((_, index) => (

        <div

          key={index}

          className="h-28 animate-pulse rounded-2xl border border-zinc-800 bg-zinc-900"

        />

      ))}

    </section>

  );

}



export default function GuardPage() {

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

            Guard

          </h1>



          <p className="mt-4 max-w-2xl text-base leading-7 text-zinc-400 sm:text-lg">

            Explore guard positions and the techniques available from each

            configuration.

          </p>

        </header>



        <Suspense fallback={<GuardPositionsLoading />}>

          <GuardPositionsList />

        </Suspense>

      </div>

    </main>

  );

}