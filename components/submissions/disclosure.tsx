import type { ReactNode } from "react";

type DisclosureProps = {
  summary: string;
  children: ReactNode;
  className?: string;
};

// A native <details> element: works without JavaScript and is keyboard friendly.
export default function Disclosure({
  summary,
  children,
  className = "",
}: DisclosureProps) {
  return (
    <details
      className={`group rounded-xl border border-zinc-800 bg-zinc-900 ${className}`}
    >
      <summary className="flex cursor-pointer list-none items-center justify-between gap-3 px-4 py-3 text-sm font-medium text-zinc-300 transition hover:text-emerald-400 [&::-webkit-details-marker]:hidden">
        <span>{summary}</span>
        <span
          aria-hidden="true"
          className="text-lg leading-none text-zinc-500 transition group-open:rotate-45"
        >
          +
        </span>
      </summary>
      <div className="border-t border-zinc-800 px-4 py-4">{children}</div>
    </details>
  );
}
