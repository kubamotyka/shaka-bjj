import Link from "next/link";
import { Suspense } from "react";
import { signOut } from "@/app/auth/actions";
import { getCurrentProfile, isStaff } from "@/lib/auth/profile";

export default function SiteHeader() {
  return (
    <header className="border-b border-zinc-800 bg-zinc-950">
      <div className="mx-auto flex h-14 w-full max-w-5xl items-center justify-between px-5 sm:px-8">
        <Link
          href="/"
          className="text-base font-bold tracking-tight text-white transition hover:text-emerald-400"
        >
          Shaka BJJ
        </Link>

        <Suspense fallback={<div aria-hidden="true" className="h-8 w-40" />}>
          <UserMenu />
        </Suspense>
      </div>
    </header>
  );
}

async function UserMenu() {
  const profile = await getCurrentProfile();

  if (!profile) {
    return (
      <nav className="flex items-center gap-4">
        <Link
          href="/auth/login"
          className="text-sm font-medium text-zinc-400 transition hover:text-emerald-400"
        >
          Log in
        </Link>
        <Link
          href="/auth/sign-up"
          className="rounded-lg bg-emerald-500 px-3.5 py-1.5 text-sm font-semibold text-zinc-950 transition hover:bg-emerald-400"
        >
          Sign up
        </Link>
      </nav>
    );
  }

  const name = profile.display_name ?? profile.email ?? "Account";
  const staffLabel =
    profile.role === "owner"
      ? "Owner"
      : profile.role === "admin"
        ? "Admin"
        : null;

  const linkClass =
    "text-sm font-medium text-zinc-400 transition hover:text-emerald-400";

  return (
    <div className="flex items-center gap-3 sm:gap-4">
      {profile.is_banned ? (
        <span className="hidden rounded-full bg-red-500/10 px-2.5 py-1 text-xs font-medium text-red-300 sm:inline-block">
          Restricted
        </span>
      ) : staffLabel ? (
        <span className="hidden rounded-full bg-emerald-400/10 px-2.5 py-1 text-xs font-medium text-emerald-400 sm:inline-block">
          {staffLabel}
        </span>
      ) : null}

      {isStaff(profile) ? (
        <Link href="/admin/techniques/new" className={linkClass}>
          Add technique
        </Link>
      ) : (
        <>
          <Link href="/submit/technique" className={linkClass}>
            Suggest
          </Link>
          <Link href="/account/submissions" className={linkClass}>
            Submissions
          </Link>
        </>
      )}

      <span
        className="hidden max-w-[10rem] truncate text-sm text-zinc-500 lg:inline"
        title={name}
      >
        {name}
      </span>

      <form action={signOut}>
        <button type="submit" className={linkClass}>
          Log out
        </button>
      </form>
    </div>
  );
}
