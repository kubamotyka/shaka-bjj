import { cache } from "react";
import { notFound, redirect } from "next/navigation";
import { createClient } from "@/lib/supabase/server";

export type UserRole = "user" | "admin" | "owner";

export type CurrentProfile = {
  id: string;
  email: string | null;
  display_name: string | null;
  role: UserRole;
  is_banned: boolean;
};

export function isStaff(profile: CurrentProfile | null): boolean {
  return (
    profile !== null &&
    !profile.is_banned &&
    (profile.role === "admin" || profile.role === "owner")
  );
}

/**
 * The authenticated user, verified with the Supabase Auth server.
 * Cached per request.
 */
export const getCurrentUser = cache(async () => {
  const supabase = await createClient();
  const {
    data: { user },
  } = await supabase.auth.getUser();

  return user;
});

/**
 * The profile (role, ban status) of the current user, or null when logged out.
 * Cached per request. Must be called inside a <Suspense> boundary.
 */
export const getCurrentProfile = cache(
  async (): Promise<CurrentProfile | null> => {
    const user = await getCurrentUser();

    if (!user) {
      return null;
    }

    const supabase = await createClient();
    const { data, error } = await supabase
      .from("profiles")
      .select("id, email, display_name, role, is_banned")
      .eq("id", user.id)
      .maybeSingle();

    if (error || !data) {
      if (error) {
        console.error(`Failed to load profile: ${error.message}`);
      }

      // Least privilege when the profile row is missing or unreadable.
      return {
        id: user.id,
        email: user.email ?? null,
        display_name: null,
        role: "user",
        is_banned: false,
      };
    }

    return data as CurrentProfile;
  },
);

/** Redirects to the login page when nobody is logged in. */
export async function requireUser(nextPath: string): Promise<CurrentProfile> {
  const profile = await getCurrentProfile();

  if (!profile) {
    redirect(`/auth/login?next=${encodeURIComponent(nextPath)}`);
  }

  return profile;
}

/** Admin or owner only. Everyone else gets a 404, so the page stays hidden. */
export async function requireStaff(nextPath: string): Promise<CurrentProfile> {
  const profile = await requireUser(nextPath);

  if (!isStaff(profile)) {
    notFound();
  }

  return profile;
}

/** Owner only. Everyone else gets a 404. */
export async function requireOwner(nextPath: string): Promise<CurrentProfile> {
  const profile = await requireUser(nextPath);

  if (profile.is_banned || profile.role !== "owner") {
    notFound();
  }

  return profile;
}
