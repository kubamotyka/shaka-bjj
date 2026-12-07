"use client";



import Link from "next/link";

import { FormEvent, useState } from "react";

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

        "Account created. Check your email if email confirmation is enabled."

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

    <main className="mx-auto flex min-h-[70vh] w-full max-w-md items-center px-4 py-12">

      <div className="w-full">

        <h1 className="text-3xl font-bold">Create account</h1>



        <p className="mt-2 text-sm text-gray-600">

          Create your account to get started.

        </p>



        <form onSubmit={handleSubmit} className="mt-8 space-y-5">

          <div>

            <label

              htmlFor="email"

              className="mb-2 block text-sm font-medium"

            >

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

              className="w-full rounded-lg border border-gray-300 px-4 py-3 outline-none focus:border-black"

              placeholder="you@example.com"

            />

          </div>



          <div>

            <label

              htmlFor="password"

              className="mb-2 block text-sm font-medium"

            >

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

              className="w-full rounded-lg border border-gray-300 px-4 py-3 outline-none focus:border-black"

              placeholder="At least 6 characters"

            />

          </div>



          <div>

            <label

              htmlFor="confirmPassword"

              className="mb-2 block text-sm font-medium"

            >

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

              className="w-full rounded-lg border border-gray-300 px-4 py-3 outline-none focus:border-black"

              placeholder="Repeat your password"

            />

          </div>



          {error && (

            <div

              role="alert"

              className="rounded-lg border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-700"

            >

              {error}

            </div>

          )}



          {message && (

            <div

              role="status"

              className="rounded-lg border border-green-200 bg-green-50 px-4 py-3 text-sm text-green-700"

            >

              {message}

            </div>

          )}



          <button

            type="submit"

            disabled={isLoading}

            className="w-full rounded-lg bg-black px-4 py-3 font-medium text-white transition-opacity disabled:cursor-not-allowed disabled:opacity-50"

          >

            {isLoading ? "Creating account..." : "Create account"}

          </button>

        </form>



        <p className="mt-6 text-center text-sm text-gray-600">

          Already have an account?{" "}

          <Link

            href="/auth/login"

            className="font-medium text-black underline underline-offset-4"

          >

            Log in

          </Link>

        </p>

      </div>
    </main>
  );
}