import type { Metadata } from "next";
import { redirect } from "next/navigation";
import { Suspense } from "react";
import { getCurrentUser } from "@/lib/auth/profile";
import { safeNextPath } from "@/lib/auth/redirect";
import LoginForm from "./login-form";

export const metadata: Metadata = {
  title: "Log in",
};

const ERROR_MESSAGES: Record<string, string> = {
  oauth_failed: "Google sign-in did not complete. Please try again.",
  confirmation_failed:
    "That confirmation link is invalid or has expired. Please log in or sign up again.",
};

function firstValue(value: string | string[] | undefined) {
  return Array.isArray(value) ? value[0] : value;
}

async function LoginContent({
  searchParams,
}: {
  searchParams: PageProps<"/auth/login">["searchParams"];
}) {
  const params = await searchParams;
  const next = safeNextPath(firstValue(params.next));
  const errorKey = firstValue(params.error);

  // Already logged in: nothing to do here.
  const user = await getCurrentUser();

  if (user) {
    redirect(next);
  }

  const initialError = errorKey
    ? (ERROR_MESSAGES[errorKey] ?? "Something went wrong. Please try again.")
    : null;

  return <LoginForm next={next} initialError={initialError} />;
}

export default function LoginPage(props: PageProps<"/auth/login">) {
  return (
    <main className="flex-1 bg-zinc-950 text-white">
      <Suspense fallback={<div className="mx-auto h-96 w-full max-w-md" />}>
        <LoginContent searchParams={props.searchParams} />
      </Suspense>
    </main>
  );
}
