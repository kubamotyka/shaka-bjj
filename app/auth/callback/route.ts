import { type NextRequest, NextResponse } from "next/server";
import { safeNextPath } from "@/lib/auth/redirect";
import { createClient } from "@/lib/supabase/server";

const NEXT_COOKIE = "auth_next";

function readNextPath(request: NextRequest): string {
  const raw = request.cookies.get(NEXT_COOKIE)?.value;

  if (!raw) {
    return "/";
  }

  try {
    return safeNextPath(decodeURIComponent(raw));
  } catch {
    return "/";
  }
}

// Behind a proxy or load balancer the public host is in x-forwarded-host.
function getBaseUrl(request: NextRequest): string {
  const { origin } = new URL(request.url);
  const forwardedHost = request.headers.get("x-forwarded-host");

  if (process.env.NODE_ENV === "development" || !forwardedHost) {
    return origin;
  }

  const forwardedProto = request.headers
    .get("x-forwarded-proto")
    ?.split(",")[0]
    ?.trim();
  const protocol = forwardedProto === "http" ? "http" : "https";

  return `${protocol}://${forwardedHost}`;
}

function redirectTo(base: string, path: string): NextResponse {
  const response = NextResponse.redirect(`${base}${path}`);

  // The "next" cookie is single-use.
  response.cookies.set(NEXT_COOKIE, "", { path: "/", maxAge: 0 });

  return response;
}

export async function GET(request: NextRequest) {
  const { searchParams } = new URL(request.url);
  const base = getBaseUrl(request);
  const code = searchParams.get("code");
  const failurePath = "/auth/login?error=oauth_failed";

  // Google (or the user) cancelled, or the link was opened without a code.
  if (!code || searchParams.get("error")) {
    return redirectTo(base, failurePath);
  }

  try {
    const supabase = await createClient();
    const { error } = await supabase.auth.exchangeCodeForSession(code);

    if (error) {
      return redirectTo(base, failurePath);
    }
  } catch {
    return redirectTo(base, failurePath);
  }

  return redirectTo(base, readNextPath(request));
}
