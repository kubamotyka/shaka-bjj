import { createServerClient } from "@supabase/ssr";
import { cookies } from "next/headers";
import { io } from "next/cache";
import { getSupabaseEnv } from "@/lib/supabase/env";

export async function createClient() {
  const cookieStore = await cookies();

  // Everything that talks to Supabase from the server is request-time work:
  // checking a session compares the token expiry with the current time. During
  // prerendering and prefetching cookies() is already available, so without
  // this Next.js would also run that code and fail with "unstable value
  // Date.now()". io() stops prerendering here and is a no-op in real requests.
  // Keep it after cookies(): the other way round breaks re-rendering a page
  // after a Server Action.
  await io();

  const env = getSupabaseEnv();

  if (!env) {
    throw new Error("Missing Supabase environment variables");
  }

  return createServerClient(env.url, env.key, {
    cookies: {
      getAll() {
        return cookieStore.getAll();
      },

      setAll(cookiesToSet) {
        try {
          cookiesToSet.forEach(({ name, value, options }) => {
            cookieStore.set(name, value, options);
          });
        } catch {
          // Server Components cannot write cookies.
          // The session is refreshed in proxy.ts instead.
        }
      },
    },
  });
}
