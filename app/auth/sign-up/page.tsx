"use client";

import Link from "next/link";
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
  successClass,
} from "@/app/auth/styles";
import { createClient } from "@/lib/supabase/client";

export default function SignUpPage() {
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [confirmPassword, setConfirmPassword] = useState("");
  const [error, setError] = useState<string | null>(null);
  const [message, setMessage] = useState<string | null>(null);
  const [isLoading, setIsLoading] = useState(false);

  async function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();

    setError(null);
    setMessage(null);

    if (password !== confirmPassword) {
      setError("Passwords do not match.");
      return;
    }

    if (password.length < 6) {
      setError("Password must be at least 6 characters.");
      return;
    }

    setIsLoading(true);

    try {
      const supabase = createClient();

      const { error: signUpError } = await supabase.auth.signUp({
        email,
        password,
        options: {
          emailRedirectTo: `${window.location.origin}/auth/confirm`,
        },
      });

      if (signUpError) {
        setError(signUpError.message);
        return;
      }

      setMessage(
        "Account created. Check your email if email confirmation is enabled.",
      );
      setEmail("");
      setPassword("");
      setConfirmPassword("");
    } catch {
      setError("Something went wrong. Please try again.");
    } finally {
      setIsLoading(false);
    }
  }

  return (
    <main className="flex-1 bg-zinc-950 text-white">
      <div className="mx-auto w-full max-w-md px-5 py-10 sm:py-16">
        <p className={eyebrowClass}>Join</p>
        <h1 className="text-4xl font-bold tracking-tight">Create account</h1>
        <p className="mt-3 text-zinc-400">
          An account lets you suggest techniques and report broken links.
        </p>

        <div className={`${cardClass} mt-8`}>
          <GoogleButton next="/" label="Sign up with Google" />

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
                autoComplete="new-password"
                required
                minLength={6}
                value={password}
                onChange={(event) => setPassword(event.target.value)}
                className={inputClass}
                placeholder="At least 6 characters"
              />
            </div>

            <div>
              <label htmlFor="confirmPassword" className={labelClass}>
                Confirm password
              </label>
              <input
                id="confirmPassword"
                name="confirmPassword"
                type="password"
                autoComplete="new-password"
                required
                minLength={6}
                value={confirmPassword}
                onChange={(event) => setConfirmPassword(event.target.value)}
                className={inputClass}
                placeholder="Repeat your password"
              />
            </div>

            {error && (
              <div role="alert" className={errorClass}>
                {error}
              </div>
            )}

            {message && (
              <div role="status" className={successClass}>
                {message}
              </div>
            )}

            <button
              type="submit"
              disabled={isLoading}
              className={primaryButtonClass}
            >
              {isLoading ? "Creating account..." : "Create account"}
            </button>
          </form>
        </div>

        <p className="mt-6 text-center text-sm text-zinc-400">
          Already have an account?{" "}
          <Link href="/auth/login" className={linkClass}>
            Log in
          </Link>
        </p>
      </div>
    </main>
  );
}
