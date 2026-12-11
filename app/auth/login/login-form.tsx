"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { type FormEvent, useState } from "react";
import GoogleButton from "@/app/auth/google-button";
import {
  cardClass,
  errorClass,
  eyebrowClass,
  inputClass,
  labelClass,
  linkClass,
  primaryButtonClass,
} from "@/app/auth/styles";
import { createClient } from "@/lib/supabase/client";

type LoginFormProps = {
  next: string;
  initialError: string | null;
};

export default function LoginForm({ next, initialError }: LoginFormProps) {
  const router = useRouter();
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState<string | null>(initialError);
  const [isLoading, setIsLoading] = useState(false);

  async function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError(null);
    setIsLoading(true);

    try {
      const supabase = createClient();
      const { error: signInError } = await supabase.auth.signInWithPassword({
        email,
        password,
      });

      if (signInError) {
        setError(signInError.message);
        return;
      }

      router.replace(next);
      router.refresh();
    } catch {
      setError("Something went wrong. Please try again.");
    } finally {
      setIsLoading(false);
    }
  }

  return (
    <div className="mx-auto w-full max-w-md px-5 py-10 sm:py-16">
      <p className={eyebrowClass}>Welcome back</p>
      <h1 className="text-4xl font-bold tracking-tight">Log in</h1>
      <p className="mt-3 text-zinc-400">
        Log in to suggest techniques and report broken links.
      </p>

      <div className={`${cardClass} mt-8`}>
        {error && (
          <div role="alert" className={`${errorClass} mb-5`}>
            {error}
          </div>
        )}

        <GoogleButton next={next} />

        <div className="my-6 flex items-center gap-3 text-xs uppercase tracking-widest text-zinc-500">
          <span className="h-px flex-1 bg-zinc-800" />
          or
          <span className="h-px flex-1 bg-zinc-800" />
        </div>

        <form onSubmit={handleSubmit} className="space-y-5">
          <div>
            <label htmlFor="email" className={labelClass}>
              Email
            </label>
            <input
              id="email"
              name="email"
              type="email"
              autoComplete="email"
              required
              value={email}
              onChange={(event) => setEmail(event.target.value)}
              className={inputClass}
              placeholder="you@example.com"
            />
          </div>

          <div>
            <label htmlFor="password" className={labelClass}>
              Password
            </label>
            <input
              id="password"
              name="password"
              type="password"
              autoComplete="current-password"
              required
              value={password}
              onChange={(event) => setPassword(event.target.value)}
              className={inputClass}
              placeholder="Your password"
            />
          </div>

          <button
            type="submit"
            disabled={isLoading}
            className={primaryButtonClass}
          >
            {isLoading ? "Logging in..." : "Log in"}
          </button>
        </form>
      </div>

      <p className="mt-6 text-center text-sm text-zinc-400">
        No account yet?{" "}
        <Link href="/auth/sign-up" className={linkClass}>
          Sign up
        </Link>
      </p>
    </div>
  );
}
