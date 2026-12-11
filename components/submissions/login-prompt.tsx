import Link from "next/link";
import type { ReactNode } from "react";
import { linkClass } from "@/app/auth/styles";

type LoginPromptProps = {
  next: string;
  children: ReactNode;
};

export default function LoginPrompt({ next, children }: LoginPromptProps) {
  return (
    <p className="text-sm text-zinc-400">
      {children}{" "}
      <Link
        href={`/auth/login?next=${encodeURIComponent(next)}`}
        className={linkClass}
      >
        Log in
      </Link>{" "}
      or{" "}
      <Link href="/auth/sign-up" className={linkClass}>
        sign up
      </Link>
      .
    </p>
  );
}
