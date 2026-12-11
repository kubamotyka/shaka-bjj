/**
 * Accepts only paths inside this app, so "next" can never be used for an
 * open redirect, and never points back at an auth page (redirect loop).
 */
export function safeNextPath(
  value: string | null | undefined,
  fallback = "/",
): string {
  if (!value) {
    return fallback;
  }

  if (!value.startsWith("/")) {
    return fallback;
  }

  // "//evil.com" and "/\evil.com" are treated as external URLs by browsers.
  if (value.startsWith("//") || value.startsWith("/\\")) {
    return fallback;
  }

  // Control characters (e.g. newlines) are never legitimate in a path.
  if (/[\u0000-\u001f\u007f]/.test(value)) {
    return fallback;
  }

  if (value === "/auth" || value.startsWith("/auth/")) {
    return fallback;
  }

  return value;
}
