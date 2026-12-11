export type ParsedYouTubeUrl = {
  videoId: string;
  startSeconds: number | null;
  canonicalUrl: string;
};

const VIDEO_ID = /^[A-Za-z0-9_-]{11}$/;

const HOSTS = new Set([
  "youtube.com",
  "www.youtube.com",
  "m.youtube.com",
  "youtube-nocookie.com",
  "www.youtube-nocookie.com",
  "youtu.be",
  "www.youtu.be",
]);

const MAX_START_SECONDS = 12 * 60 * 60;

// Accepts "95", "95s", "1m35s", "1h2m3s".
function parseStartSeconds(value: string | null): number | null {
  if (!value) {
    return null;
  }

  const match = /^(?:(\d+)h)?(?:(\d+)m)?(?:(\d+)s?)?$/.exec(value.trim());

  if (!match) {
    return null;
  }

  const hours = Number(match[1] ?? 0);
  const minutes = Number(match[2] ?? 0);
  const seconds = Number(match[3] ?? 0);
  const total = hours * 3600 + minutes * 60 + seconds;

  if (total <= 0 || total > MAX_START_SECONDS) {
    return null;
  }

  return total;
}

/**
 * Turns anything that looks like a YouTube link into a clean, canonical URL.
 * Returns null for other sites, malformed links and non-video pages.
 */
export function parseYouTubeUrl(input: string): ParsedYouTubeUrl | null {
  const raw = input.trim();

  if (raw.length === 0 || raw.length > 500) {
    return null;
  }

  let url: URL;

  try {
    url = new URL(/^https?:\/\//i.test(raw) ? raw : `https://${raw}`);
  } catch {
    return null;
  }

  if (url.protocol !== "https:" && url.protocol !== "http:") {
    return null;
  }

  const host = url.hostname.toLowerCase();

  if (!HOSTS.has(host)) {
    return null;
  }

  let videoId: string | null = null;

  if (host === "youtu.be" || host === "www.youtu.be") {
    videoId = url.pathname.split("/")[1] ?? null;
  } else {
    const parts = url.pathname.split("/").filter(Boolean);

    if (parts[0] === "watch") {
      videoId = url.searchParams.get("v");
    } else if (["shorts", "embed", "live", "v"].includes(parts[0] ?? "")) {
      videoId = parts[1] ?? null;
    }
  }

  if (!videoId || !VIDEO_ID.test(videoId)) {
    return null;
  }

  const startSeconds = parseStartSeconds(
    url.searchParams.get("t") ?? url.searchParams.get("start"),
  );

  const canonicalUrl =
    `https://www.youtube.com/watch?v=${videoId}` +
    (startSeconds !== null ? `&t=${startSeconds}s` : "");

  return { videoId, startSeconds, canonicalUrl };
}
