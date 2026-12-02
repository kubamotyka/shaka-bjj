import Link from "next/link";

const areas = [

  {

    name: "Standing",
    slug: "standing",
    description: "Takedowns, clinch positions and standing controls.",

  },

  {

    name: "Guard",
    slug: "guard",
    description: "Closed, open, half and other guard positions.",

  },

  {

    name: "Guard Passing",
    slug: "guard-passing",
    description: "Top positions used to control and pass the guard.",

  },

  {

    name: "Control",
    slug: "control",
    description: "Mount, side control, knee-on-belly and other pins.",

  },

  {

    name: "Back Control",
    slug: "back-control",
    description: "Positions used to control and attack from the back.",

  },

  {

    name: "Turtle",
    slug: "turtle",
    description: "Turtle positions, rides and related controls.",

  },

  {

    name: "Leg Entanglements",
    slug: "leg-entanglements",
    description: "Ashi garami, 50/50, saddle and related positions.",

  },

  {

    name: "Submission Control",
    slug: "submission-control",
    description: "Positions focused on controlling submission setups.",

  },

];



export default function Home() {

  return (

    <main className="min-h-screen bg-zinc-950 text-white">

      <div className="mx-auto w-full max-w-5xl px-5 py-10 sm:px-8 sm:py-16">

        <header className="mb-10">

          <p className="mb-2 text-sm font-semibold uppercase tracking-[0.25em] text-emerald-400">

            Shaka BJJ

          </p>



          <h1 className="text-4xl font-bold tracking-tight sm:text-5xl">

            Explore Brazilian Jiu-Jitsu

          </h1>



          <p className="mt-4 max-w-2xl text-base leading-7 text-zinc-400 sm:text-lg">

            Browse positions, techniques and curated instructional videos from

            the BJJ community.

          </p>

        </header>



        <section>

          <h2 className="mb-5 text-xl font-semibold">Positions</h2>



          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">

            {areas.map((area) => (

              <Link

                key={area.name}

                href={`/positions/${area.slug}`}

                className="group rounded-2xl border border-zinc-800 bg-zinc-900 p-5 text-left transition hover:border-emerald-500 hover:bg-zinc-900/80"

              >

                <div className="flex items-center justify-between gap-4">

                  <h3 className="text-lg font-semibold">{area.name}</h3>



                  <span

                    aria-hidden="true"

                    className="text-xl text-zinc-500 transition group-hover:translate-x-1 group-hover:text-emerald-400"

                  >

                    →

                  </span>

                </div>



                <p className="mt-2 text-sm leading-6 text-zinc-400">

                  {area.description}

                </p>

              </Link>

            ))}

          </div>

        </section>

      </div>

    </main>

  );

}